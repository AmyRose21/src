-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

return {
    setReviveMechanic = function(v0, v1, v2, v3, v4, _, v6, v7, v8, v9, v10, v11, v12) --[[ Line: 4 ]] --[[ Name: setReviveMechanic ]]
        local v13 = nil
        local v14 = nil
        local v15 = nil
        local v16 = nil
        local v17 = TweenInfo.new(0.2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false, 0)
        local v18 = TweenInfo.new(0.15, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
        local v19 = nil
        local v20 = nil
        local v21 = nil
        local v22 = nil
        local v23 = nil
        local v24 = nil
        local v25 = nil
        local v26 = v11.createMobileButton("revive", "revive", "reviveButton", false, v9, true)
        local l_message_0 = v9:WaitForChild("message")
        local l_bind_0 = l_message_0:WaitForChild("bind")
        local l_target_0 = l_message_0:WaitForChild("target")
        local function v30() --[[ Line: 48 ]] --[[ Name: hideFrame ]]
            -- upvalues: v21 (ref), v4 (copy), l_message_0 (copy), v17 (copy), v22 (ref), v23 (ref), l_bind_0 (copy), v24 (ref), l_target_0 (copy), v25 (ref), v9 (copy)
            v21 = v4:Create(l_message_0.stains.stainA, v17, {
                ImageTransparency = 1
            })
            v22 = v4:Create(l_message_0.stains.stainB, v17, {
                ImageTransparency = 1
            })
            v23 = v4:Create(l_bind_0, v17, {
                ImageTransparency = 1
            })
            v24 = v4:Create(l_target_0, v17, {
                TextTransparency = 1
            })
            v25 = v4:Create(l_target_0.stroke, v17, {
                Transparency = 1
            })
            v21:Play()
            v22:Play()
            v23:Play()
            v24:Play()
            v25:Play()
            task.delay(0.2, function() --[[ Line: 73 ]]
                -- upvalues: v9 (ref)
                v9.Visible = false
            end)
		end
        local function v33(v31, v32) --[[ Line: 80 ]] --[[ Name: reviveBindFunction ]]
            -- upvalues: v13 (ref), v0 (copy), l_bind_0 (copy), v19 (ref), v4 (copy), v18 (copy), v20 (ref), v10 (copy), v30 (copy)
            if v32 == Enum.UserInputState.Begin and v31 == "revive" and v13 ~= nil and v0:GetAttribute("isDowned") == false and v0:GetAttribute("isDead") == false then
                l_bind_0.Size = UDim2.new(0.077, 0, 0.116, 0)
                l_bind_0.Position = UDim2.new(0.454, 0, 0.803, 0)
                v19 = v4:Create(l_bind_0, v18, {
                    Size = UDim2.new(0.037, 0, 0.063, 0)
                })
                v20 = v4:Create(l_bind_0, v18, {
                    Position = UDim2.new(0.474, 0, 0.829, 0)
                })
                v19:Play()
                v20:Play()
                v10:FireServer("revive", v13)
                v13 = nil
                v30()
            end
        end
        local function _(v34) --[[ Line: 119 ]] --[[ Name: setAttribute ]]
            -- upvalues: v0 (copy), v13 (ref), v30 (copy)
            local v35 = nil
            v35 = v0:GetAttributeChangedSignal(v34):Connect(function() --[[ Line: 125 ]]
                -- upvalues: v0 (ref), v34 (copy), v13 (ref), v30 (ref)
                if v0:GetAttribute(v34) == true and v13 ~= nil then
                    v30()
                end
            end)
        end
        local v37 = nil
        local l_v0_AttributeChangedSignal_0 = v0:GetAttributeChangedSignal("isDowned")
        local v39 = "isDowned"
        local l_v39_0 = v39 --[[ copy: 37 -> 38 ]]
        v37 = l_v0_AttributeChangedSignal_0:Connect(function() --[[ Line: 125 ]]
            -- upvalues: v0 (copy), l_v39_0 (copy), v13 (ref), v30 (copy)
            if v0:GetAttribute(l_v39_0) == true and v13 ~= nil then
                v30()
            end
        end)
        v37 = nil
        l_v0_AttributeChangedSignal_0 = v0:GetAttributeChangedSignal("isDead")
        v39 = "isDead"
        v37 = l_v0_AttributeChangedSignal_0:Connect(function() --[[ Line: 125 ]]
            -- upvalues: v0 (copy), v39 (copy), v13 (ref), v30 (copy)
            if v0:GetAttribute(v39) == true and v13 ~= nil then
                v30()
            end
        end)
        v14 = v9:GetPropertyChangedSignal("Visible"):Connect(function() --[[ Line: 142 ]]
            -- upvalues: v9 (copy), v0 (copy), v26 (copy), l_message_0 (copy), v21 (ref), v4 (copy), v17 (copy), v22 (ref), v23 (ref), l_bind_0 (copy), v24 (ref), l_target_0 (copy), v25 (ref), v12 (copy), v15 (ref), v33 (copy), v8 (copy)
            if v9.Visible == true then
                if v0:GetAttribute("currentActiveDevice") == "mobile" then
                    v26.Visible = true
                else
                    l_message_0.Visible = true
                    v21 = v4:Create(l_message_0.stains.stainA, v17, {
                        ImageTransparency = 0
                    })
                    v22 = v4:Create(l_message_0.stains.stainB, v17, {
                        ImageTransparency = 0
                    })
                    v23 = v4:Create(l_bind_0, v17, {
                        ImageTransparency = 0
                    })
                    v24 = v4:Create(l_target_0, v17, {
                        TextTransparency = 0
                    })
                    v25 = v4:Create(l_target_0.stroke, v17, {
                        Transparency = 0
                    })
                    v21:Play()
                    v22:Play()
                    v23:Play()
                    v24:Play()
                    v25:Play()
                    if v0:GetAttribute("currentActiveDevice") == "computer" then
                        l_bind_0.Image = "rbxassetid://" .. v12.requestAsset("bindIcons", "R")
                    elseif v0:GetAttribute("currentActiveDevice") == "xbox" then
                        l_bind_0.Image = "rbxassetid://" .. v12.requestAsset("bindIcons", "ButtonY")
                    elseif v0:GetAttribute("currentActiveDevice") == "playstation" then
                        l_bind_0.Image = "rbxassetid://" .. v12.requestAsset("bindIcons", "ButtonTriangle")
                    end
                end
                v15 = v26.button.MouseButton1Click:Connect(function() --[[ Line: 198 ]]
                    -- upvalues: v33 (ref)
                    v33("revive", Enum.UserInputState.Begin)
                end)
                v8:BindActionAtPriority("revive", v33, false, 2010, Enum.KeyCode.R, Enum.KeyCode.ButtonY)
                return
            else
                if v15 ~= nil then
                    v15:Disconnect()
                    v15 = nil
                end
                v26.Visible = false
                l_message_0.Visible = false
                v8:UnbindAction("revive")
                return
            end
        end)
        v16 = v6:GetInstanceAddedSignal("alive"):Connect(function(v41) --[[ Line: 227 ]]
            -- upvalues: v2 (copy), v16 (ref), v1 (copy), v7 (copy), v6 (copy), v0 (copy), v13 (ref), v3 (copy), v9 (copy), l_message_0 (copy), v26 (copy), v30 (copy)
            if v41 == v2 then
                v16:Disconnect()
                v16 = nil
                local v42 = nil
                local v43 = false
                do
                    local l_v42_0, l_v43_0 = v42, v43
                    local _ = function() --[[ Line: 247 ]] --[[ Name: checkForDownedTargets ]]
                        -- upvalues: v1 (ref), v2 (ref), l_v42_0 (ref), v7 (ref), l_v43_0 (ref), v6 (ref), v0 (ref), v13 (ref), v3 (ref), v9 (ref), l_message_0 (ref), v26 (ref), v30 (ref)
                        local l_v1_FirstChild_0 = v1:FindFirstChild(v2.Name)
                        l_v42_0 = v7.Stepped:Connect(function() --[[ Line: 253 ]]
                            -- upvalues: l_v43_0 (ref), v6 (ref), l_v1_FirstChild_0 (copy), v0 (ref), v13 (ref), v2 (ref), v3 (ref), v9 (ref), l_message_0 (ref), v26 (ref), v30 (ref), v7 (ref)
                            if l_v43_0 == false and #v6:GetTagged("downed") > 0 then
                                if l_v1_FirstChild_0 ~= nil and l_v1_FirstChild_0:FindFirstChild("grabbed") then
                                    return
                                elseif v0:GetAttribute("isDowned") == false and v0:GetAttribute("isDead") == false and v13 == nil and v6:HasTag(v2, "alive") then
                                    l_v43_0 = true
                                    local v47 = 10
                                    local v48 = v6:HasTag(v2, "team1") and "team1" or v6:HasTag(v2, "team2") and "team2" or nil
                                    for _, v50 in pairs(v6:GetTagged("downed")) do
                                        if v50:FindFirstChild("HumanoidRootPart") and v50 ~= v2 then
                                            local l_HumanoidRootPart_0 = v50.HumanoidRootPart
                                            local v52 = v6:HasTag(v50, "team1") and "team1" or v6:HasTag(v50, "team2") and "team2" or nil
                                            if (v3.Position - l_HumanoidRootPart_0.Position).Magnitude < v47 and (v48 == v52 or v52 == nil) then
                                                v47 = (v3.Position - l_HumanoidRootPart_0.Position).Magnitude
                                                if v13 ~= v50 then
                                                    v13 = v50
                                                end
                                            end
                                        end
                                    end
                                    if v13 ~= nil then
                                        v9.Visible = true
                                        l_message_0.target.Text = "Revive " .. v13.Name
                                        v26.button.message.Text = l_message_0.target.Text
                                        local l_HumanoidRootPart_1 = v13:WaitForChild("HumanoidRootPart")
                                        local v54 = 0
                                        local v55 = false
                                        local v56 = nil
                                        local v57 = nil
                                        local v58 = nil
                                        local v59 = nil
                                        v56 = v6:GetInstanceRemovedSignal("alive"):Connect(function(v60) --[[ Line: 339 ]]
                                            -- upvalues: v2 (ref), v30 (ref)
                                            if v60 == v2 then
                                                v30()
                                            end
                                        end)
                                        v57 = v6:GetInstanceRemovedSignal("downed"):Connect(function(v61) --[[ Line: 349 ]]
                                            -- upvalues: v13 (ref), v30 (ref)
                                            if v61 == v13 then
                                                v30()
                                            end
                                        end)
                                        do
                                            local l_v54_0, l_v55_0, l_v56_0, l_v57_0, l_v58_0, l_v59_0 = v54, v55, v56, v57, v58, v59
                                            l_v58_0 = v7.Stepped:Connect(function() --[[ Line: 359 ]]
                                                -- upvalues: l_v55_0 (ref), l_v54_0 (ref), v3 (ref), l_HumanoidRootPart_1 (copy), l_v1_FirstChild_0 (ref), v30 (ref), v6 (ref), v13 (ref), v2 (ref), v48 (copy)
                                                if l_v55_0 == false then
                                                    l_v55_0 = true
                                                    l_v54_0 = math.floor((v3.Position - l_HumanoidRootPart_1.Position).Magnitude)
                                                    if l_v54_0 > 10 or l_v1_FirstChild_0 ~= nil and l_v1_FirstChild_0:FindFirstChild("grabbed") then
                                                        v30()
                                                    else
                                                        for _, v69 in pairs(v6:GetTagged("downed")) do
                                                            if v69 ~= v13 and v69 ~= v2 and v69:FindFirstChild("HumanoidRootPart") then
                                                                local l_HumanoidRootPart_2 = v69.HumanoidRootPart
                                                                local v71 = v6:HasTag(v69, "team1") and "team1" or v6:HasTag(v69, "team2") and "team2" or nil
                                                                if (v3.Position - l_HumanoidRootPart_2.Position).Magnitude < l_v54_0 and (v48 == v71 or v71 == nil) then
                                                                    v30()
                                                                end
                                                            end
                                                        end
                                                    end
                                                    task.wait(0.2)
                                                    l_v55_0 = false
                                                end
                                            end)
                                            l_v59_0 = v9:GetPropertyChangedSignal("Visible"):Connect(function() --[[ Line: 409 ]]
                                                -- upvalues: v9 (ref), l_v59_0 (ref), l_v56_0 (ref), l_v57_0 (ref), l_v58_0 (ref), v13 (ref)
                                                if v9.Visible == false then
                                                    l_v59_0:Disconnect()
                                                    l_v59_0 = nil
                                                    l_v56_0:Disconnect()
                                                    l_v56_0 = nil
                                                    l_v57_0:Disconnect()
                                                    l_v57_0 = nil
                                                    l_v58_0:Disconnect()
                                                    l_v58_0 = nil
                                                    v13 = nil
                                                end
                                            end)
                                        end
                                    end
                                    task.wait(0.2)
                                    l_v43_0 = false
                                end
                            end
                        end)
                    end
                    local l_v1_FirstChild_1 = v1:FindFirstChild(v2.Name)
                    l_v42_0 = v7.Stepped:Connect(function() --[[ Line: 253 ]]
                        -- upvalues: l_v43_0 (ref), v6 (ref), l_v1_FirstChild_1 (copy), v0 (ref), v13 (ref), v2 (ref), v3 (ref), v9 (ref), l_message_0 (ref), v26 (ref), v30 (ref), v7 (ref)
                        if l_v43_0 == false and #v6:GetTagged("downed") > 0 then
                            if l_v1_FirstChild_1 ~= nil and l_v1_FirstChild_1:FindFirstChild("grabbed") then
                                return
                            elseif v0:GetAttribute("isDowned") == false and v0:GetAttribute("isDead") == false and v13 == nil and v6:HasTag(v2, "alive") then
                                l_v43_0 = true
                                local v74 = 10
                                local v75 = v6:HasTag(v2, "team1") and "team1" or v6:HasTag(v2, "team2") and "team2" or nil
                                for _, v77 in pairs(v6:GetTagged("downed")) do
                                    if v77:FindFirstChild("HumanoidRootPart") and v77 ~= v2 then
                                        local l_HumanoidRootPart_3 = v77.HumanoidRootPart
                                        local v79 = v6:HasTag(v77, "team1") and "team1" or v6:HasTag(v77, "team2") and "team2" or nil
                                        if (v3.Position - l_HumanoidRootPart_3.Position).Magnitude < v74 and (v75 == v79 or v79 == nil) then
                                            v74 = (v3.Position - l_HumanoidRootPart_3.Position).Magnitude
                                            if v13 ~= v77 then
                                                v13 = v77
                                            end
                                        end
                                    end
                                end
                                if v13 ~= nil then
                                    v9.Visible = true
                                    l_message_0.target.Text = "Revive " .. v13.Name
                                    v26.button.message.Text = l_message_0.target.Text
                                    local l_HumanoidRootPart_4 = v13:WaitForChild("HumanoidRootPart")
                                    local v81 = 0
                                    local v82 = false
                                    local v83 = nil
                                    local v84 = nil
                                    local v85 = nil
                                    local v86 = nil
                                    v83 = v6:GetInstanceRemovedSignal("alive"):Connect(function(v87) --[[ Line: 339 ]]
                                        -- upvalues: v2 (ref), v30 (ref)
                                        if v87 == v2 then
                                            v30()
                                        end
                                    end)
                                    v84 = v6:GetInstanceRemovedSignal("downed"):Connect(function(v88) --[[ Line: 349 ]]
                                        -- upvalues: v13 (ref), v30 (ref)
                                        if v88 == v13 then
                                            v30()
                                        end
                                    end)
                                    do
                                        local l_v81_0, l_v82_0, l_v83_0, l_v84_0, l_v85_0, l_v86_0 = v81, v82, v83, v84, v85, v86
                                        l_v85_0 = v7.Stepped:Connect(function() --[[ Line: 359 ]]
                                            -- upvalues: l_v82_0 (ref), l_v81_0 (ref), v3 (ref), l_HumanoidRootPart_4 (copy), l_v1_FirstChild_1 (ref), v30 (ref), v6 (ref), v13 (ref), v2 (ref), v75 (copy)
                                            if l_v82_0 == false then
                                                l_v82_0 = true
                                                l_v81_0 = math.floor((v3.Position - l_HumanoidRootPart_4.Position).Magnitude)
                                                if l_v81_0 > 10 or l_v1_FirstChild_1 ~= nil and l_v1_FirstChild_1:FindFirstChild("grabbed") then
                                                    v30()
                                                else
                                                    for _, v96 in pairs(v6:GetTagged("downed")) do
                                                        if v96 ~= v13 and v96 ~= v2 and v96:FindFirstChild("HumanoidRootPart") then
                                                            local l_HumanoidRootPart_5 = v96.HumanoidRootPart
                                                            local v98 = v6:HasTag(v96, "team1") and "team1" or v6:HasTag(v96, "team2") and "team2" or nil
                                                            if (v3.Position - l_HumanoidRootPart_5.Position).Magnitude < l_v81_0 and (v75 == v98 or v98 == nil) then
                                                                v30()
                                                            end
                                                        end
                                                    end
                                                end
                                                task.wait(0.2)
                                                l_v82_0 = false
                                            end
                                        end)
                                        l_v86_0 = v9:GetPropertyChangedSignal("Visible"):Connect(function() --[[ Line: 409 ]]
                                            -- upvalues: v9 (ref), l_v86_0 (ref), l_v83_0 (ref), l_v84_0 (ref), l_v85_0 (ref), v13 (ref)
                                            if v9.Visible == false then
                                                l_v86_0:Disconnect()
                                                l_v86_0 = nil
                                                l_v83_0:Disconnect()
                                                l_v83_0 = nil
                                                l_v84_0:Disconnect()
                                                l_v84_0 = nil
                                                l_v85_0:Disconnect()
                                                l_v85_0 = nil
                                                v13 = nil
                                            end
                                        end)
                                    end
                                end
                                task.wait(0.2)
                                l_v43_0 = false
                            end
                        end
                    end)
                end
            end
        end)
    end
}