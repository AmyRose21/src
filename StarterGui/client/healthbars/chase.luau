-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local v0 = {}
v0.setChaseStateVariables = function(v1, v2, v3, v4, v5, v6, _) --[[ Line: 3 ]] --[[ Name: setChaseStateVariables ]]
    -- upvalues: v0 (copy)
    local v8 = TweenInfo.new(0.1, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
    local v9 = TweenInfo.new(0.3, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
    local v10 = "rbxassetid://" .. 14889589092
    local v11 = "rbxassetid://" .. 14889868680
    local v12 = "rbxassetid://" .. 75928829449332
    local v13 = "rbxassetid://" .. 111248573942376
    local v14 = "rbxassetid://" .. 95802377233905
    local v15 = "rbxassetid://" .. 97767254757446
    local v16 = "rbxassetid://" .. 134033677360013
    local v17 = "rbxassetid://" .. 112999054137115
    local function v21(v18) --[[ Line: 32 ]] --[[ Name: disconnectConnections ]]
        for _, v20 in pairs(v18) do
            if v20 ~= nil then
                v20:Disconnect()
                v20 = nil
            end
        end
    end
    local function v25(v22, v23, v24) --[[ Line: 49 ]] --[[ Name: setChaseHands ]]
        -- upvalues: v5 (copy), v16 (copy), v17 (copy), v14 (copy), v15 (copy), v12 (copy), v13 (copy)
        if v5:HasTag(v22, "tailsdoll") then
            v24.Image = v16
            v24.Position = UDim2.new(0.14, 0, -0.218, 0)
            v24.Size = UDim2.new(0.214, 0, 0.721, 0)
            v23.Image = v17
            v23.Position = UDim2.new(-0.2, 0, -0.218, 0)
            v23.Size = UDim2.new(0.214, 0, 0.721, 0)
            return
        elseif v5:HasTag(v22, "kolossos") then
            v24.Image = v14
            v24.Position = UDim2.new(0, 0, -0.218, 0)
            v24.Size = UDim2.new(0.416, 0, 1.414, 0)
            v23.Image = v15
            v23.Position = UDim2.new(-0.22, 0, -0.546, 0)
            v23.Size = UDim2.new(0.231, 0, 1.049, 0)
            return
        else
            v24.Image = v12
            v24.Position = UDim2.new(0.14, 0, -0.218, 0)
            v24.Size = UDim2.new(0.214, 0, 0.721, 0)
            v23.Image = v13
            v23.Position = UDim2.new(-0.2, 0, -0.218, 0)
            v23.Size = UDim2.new(0.214, 0, 0.721, 0)
            return
        end
    end
    v0.setChaseStates = function() --[[ Line: 104 ]] --[[ Name: setChaseStates ]]
        -- upvalues: v2 (copy), v6 (copy), v1 (copy), v25 (copy)
        local v26 = nil
        v26 = v2.OnClientEvent:Connect(function(v27, v28, v29) --[[ Line: 110 ]]
            -- upvalues: v6 (ref), v1 (ref), v25 (ref)
            if v28 ~= nil then
                local v30 = nil
                if v6.list:FindFirstChild(v28.Name) then
                    v30 = v6.list[v28.Name]
                elseif v6:FindFirstChild("player") and v28.Name == v1.Name then
                    v30 = v6.player
                end
                if v30 ~= nil then
                    local l_healthbar_0 = v30:WaitForChild("healthbar")
                    local l_chase_0 = l_healthbar_0:WaitForChild("chase")
                    local l_secondaryChase_0 = l_healthbar_0:WaitForChild("secondaryChase")
                    local l_minionChase_0 = l_healthbar_0:WaitForChild("minionChase")
                    local l_left_0 = l_chase_0:WaitForChild("left")
                    local l_left_1 = l_secondaryChase_0:WaitForChild("left")
                    local l_right_0 = l_chase_0:WaitForChild("right")
                    local l_right_1 = l_secondaryChase_0:WaitForChild("right")
                    if v27 == "beingChased" or v27 == "doubleChase" then
                        v25(v29, l_right_0, l_left_0)
                        l_chase_0.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
                        return
                    elseif v27 == "doubleChase" then
                        v25(v29, l_right_1, l_left_1)
                        l_secondaryChase_0.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
                        return
                    elseif v27 == "notBeingChased" then
                        l_chase_0.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
                        l_secondaryChase_0.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
                        return
                    elseif v27 == "minionBeingChased" then
                        l_minionChase_0.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
                        return
                    elseif v27 == "minionNotBeingChased" then
                        l_minionChase_0.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
                    end
                end
            end
        end)
    end
    v0.setChaseAnimations = function(v39, v40, v41, v42) --[[ Line: 194 ]] --[[ Name: setChaseAnimations ]]
        -- upvalues: v3 (copy), v8 (copy), v9 (copy), v4 (copy), v11 (copy), v10 (copy), v21 (copy)
        local v43 = nil
        local v44 = nil
        local function v65(v45, v46) --[[ Line: 202 ]] --[[ Name: setChaseState ]]
            -- upvalues: v39 (copy), v3 (ref), v8 (ref), v9 (ref), v4 (ref), v43 (ref), v44 (ref), v11 (ref), v10 (ref), v21 (ref)
            local l_right_2 = v45:WaitForChild("right")
            local l_left_2 = v45:WaitForChild("left")
            local l_Position_0 = l_right_2.Position
            local l_Position_1 = l_left_2.Position
            local v51 = nil
            local v52 = nil
            local v53 = false
            local v54 = nil
            local v55 = nil
            local v56 = nil
            v54 = v45:GetPropertyChangedSignal("BackgroundColor3"):Connect(function() --[[ Line: 231 ]]
                -- upvalues: v45 (copy), v39 (ref), v51 (ref), v52 (ref), l_right_2 (copy), l_left_2 (copy), l_Position_0 (ref), l_Position_1 (ref), v3 (ref), v8 (ref), v9 (ref), v46 (copy), v56 (ref), v4 (ref), v53 (ref), v43 (ref), v44 (ref), v11 (ref), v10 (ref), v55 (ref), v21 (ref)
                if v45.BackgroundColor3 == Color3.fromRGB(0, 255, 0) then
                    if v39:FindFirstChild("grabbed") == nil or v51 == nil and v52 == nil then
                        v51 = {
                            l_right_2.Image, 
                            l_right_2.Position, 
                            l_right_2.Size
                        }
                        v52 = {
                            l_left_2.Image, 
                            l_left_2.Position, 
                            l_left_2.Size
                        }
                    end
                    l_Position_0 = l_right_2.Position
                    l_Position_1 = l_left_2.Position
                    l_right_2.ImageTransparency = 0
                    l_left_2.ImageTransparency = 0
                    v45.Visible = true
                    local v57 = v3:Create(l_right_2, v8, {
                        ImageTransparency = 1
                    })
                    local v58 = v3:Create(l_left_2, v8, {
                        ImageTransparency = 1
                    })
                    local v59 = v3:Create(l_right_2, v9, {
                        ImageTransparency = v46
                    })
                    local v60 = v3:Create(l_left_2, v9, {
                        ImageTransparency = v46
                    })
                    task.delay(3, function() --[[ Line: 269 ]]
                        -- upvalues: v45 (ref), v60 (copy), v59 (copy)
                        if v45.BackgroundColor3 ~= Color3.fromRGB(255, 0, 0) and v60 ~= nil and v59 ~= nil then
                            v60:Play()
                            v59:Play()
                        end
                    end)
                    v56 = v4.Stepped:Connect(function() --[[ Line: 286 ]]
                        -- upvalues: v53 (ref), v45 (ref), v43 (ref), v44 (ref), v39 (ref), l_left_2 (ref), v52 (ref), l_right_2 (ref), v51 (ref), l_Position_0 (ref), l_Position_1 (ref), v3 (ref), v8 (ref), v11 (ref), v10 (ref)
                        if v53 == false and v45.BackgroundColor3 == Color3.fromRGB(0, 255, 0) then
                            v53 = true
                            if v43 ~= nil then
                                v43:Cancel()
                                v43 = nil
                            end
                            if v44 ~= nil then
                                v44:Cancel()
                                v44 = nil
                            end
                            if v39:FindFirstChild("grabbed") == nil then
                                if l_left_2.Image ~= v52[1] or l_right_2.Image ~= v51[1] then
                                    l_left_2.Image = v52[1]
                                    l_left_2.Position = v52[2]
                                    l_left_2.Size = v52[3]
                                    l_right_2.Image = v51[1]
                                    l_right_2.Position = v51[2]
                                    l_right_2.Size = v51[3]
                                    l_Position_0 = v51[2]
                                    l_Position_1 = v52[2]
                                end
                                v43 = v3:Create(l_right_2, v8, {
                                    Rotation = -math.random(0, 25)
                                })
                                v43:Play()
                                v44 = v3:Create(l_left_2, v8, {
                                    Rotation = math.random(0, 25)
                                })
                                v44:Play()
                            elseif l_left_2.Image ~= v11 or l_right_2 ~= v10 then
                                l_left_2.Image = v11
                                l_left_2.Size = UDim2.new(0.214, 0, 0.721, 0)
                                l_right_2.Image = v10
                                l_right_2.Size = UDim2.new(0.214, 0, 0.721, 0)
                                l_left_2.Rotation = 90
                                l_right_2.Rotation = -90
                                l_Position_0 = UDim2.new(0.2, 0, 0, 0)
                                l_Position_1 = UDim2.new(-0.24, 0, 0, 0)
                            end
                            local v61 = math.random(-17, 17) / 1000
                            local v62 = math.random(-17, 17) / 1000
                            local v63 = math.random(-15, 15) / 1000
                            local v64 = math.random(-15, 15) / 1000
                            l_right_2.Position = l_Position_0 + UDim2.new(v61, 0, v63, 0)
                            l_left_2.Position = l_Position_1 + UDim2.new(v62, 0, v64, 0)
                            task.wait(0.05)
                            v53 = false
                        end
                    end)
                    v55 = v45:GetPropertyChangedSignal("BackgroundColor3"):Connect(function() --[[ Line: 395 ]]
                        -- upvalues: v45 (ref), l_right_2 (ref), l_Position_0 (ref), l_left_2 (ref), l_Position_1 (ref), v21 (ref), v55 (ref), v56 (ref), v57 (copy), v58 (copy)
                        if v45.BackgroundColor3 == Color3.fromRGB(255, 0, 0) then
                            l_right_2.Position = l_Position_0
                            l_left_2.Position = l_Position_1
                            v21({
                                v55, 
                                v56
                            })
                            v57:Play()
                            v58:Play()
                            task.delay(1, function() --[[ Line: 414 ]]
                                -- upvalues: v45 (ref)
                                v45.Visible = false
                            end)
                        end
                    end)
                end
            end)
        end
        v65(v40, 0.5)
        v65(v41, 0.2)
        v65(v42, 0.5)
    end
end
return v0