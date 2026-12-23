-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

return {
    turretRepair = function(v0, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18) --[[ Line: 3 ]] --[[ Name: turretRepair ]]
        local v19 = require(v18).createAbility("repairTurret", "C", "ButtonL1", "eggmanTurret", false, "empty", true)
        local l_bind_0 = v15:WaitForChild("bind")
        local l_hintText_0 = v15:WaitForChild("hintText")
        local v22 = {
            l_bind_0.bind.Size, 
            l_bind_0.bind.Position
        }
        local v23 = TweenInfo.new(0.05, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
        local v24 = nil
        local v25 = nil
        local v26 = nil
        local v27 = nil
        local v28 = nil
        local v29 = nil
        local v30 = nil
        local v31 = false
        local v32 = {
            nil, 
            8
        }
        local v33 = false
        local v34 = false
        local v35 = false
        local v36 = false
        local l_Value_0 = v2.Value
        v19[1].Visible = false
        local function v68(v38, v39) --[[ Line: 60 ]]
            -- upvalues: v32 (copy), v33 (ref), v9 (copy), v3 (copy), v13 (copy), v5 (copy), v19 (copy), v24 (ref), v8 (copy), l_bind_0 (copy), v23 (copy), v34 (ref), v12 (copy), v14 (copy), v22 (copy), v11 (copy), v4 (copy), l_hintText_0 (copy), v6 (copy), v1 (copy), v16 (copy), v0 (copy), v10 (copy), v17 (copy), v2 (copy), l_Value_0 (ref)
            if v38 == "repairTurret" and v39 == Enum.UserInputState.Begin and v32[1] ~= nil and v33 == false and v9:HasTag(v3, "alive") and v13.armCannon[1]:GetAttribute("active") == false and v13.glide[1]:GetAttribute("active") == false and v5.MoveDirection == Vector3.new(0, 0, 0, 0) then
                v33 = true
                v19[2].button.ImageColor3 = Color3.fromRGB(0, 255, 0)
                local v40 = v32[1]
                local l_repairTag_0 = v40:WaitForChild("repairTag")
                local l_health_0 = v40:WaitForChild("settings"):WaitForChild("health")
                local function v45(v43, v44) --[[ Line: 86 ]]
                    -- upvalues: v24 (ref), v8 (ref), l_bind_0 (ref), v23 (ref), v34 (ref), l_health_0 (copy), v12 (ref), v14 (ref), v40 (copy), v22 (ref)
                    if v43 == "repairThisTurret" and v44 == Enum.UserInputState.Begin then
                        v24 = v8:Create(l_bind_0.bind, v23, {
                            Size = UDim2.new(0.456, 0, 1.476, 0), 
                            Position = UDim2.new(0.269, 0, -0.283, 0)
                        })
                        v24:Play()
                        if v34 == false then
                            v34 = true
                            if l_health_0.Value < 100 then
                                v12.repairing:Play(0.1, nil, 1.3)
                            end
                            v14:FireServer("repairTurret", v40)
                            task.wait(0.1)
                            v34 = false
                            return
                        end
                    elseif v43 == "repairThisTurret" and v44 == Enum.UserInputState.End then
                        v24 = v8:Create(l_bind_0.bind, v23, {
                            Size = v22[1], 
                            Position = v22[2]
                        })
                        v24:Play()
                    end
                end
                l_repairTag_0.Enabled = true
                local v46 = v11.turretRadius:Clone()
                v46.CFrame = v40:GetPivot() * CFrame.Angles(-1.5707963267948966, 0, 0)
                v46.Parent = v40
                local l_Position_0 = v4.Position
                local l_Position_1 = v40.PrimaryPart.Position
                v4.CFrame = CFrame.new(l_Position_0, (Vector3.new(l_Position_1.X, l_Position_0.Y, l_Position_1.Z)))
                local v49 = nil
                local v50 = nil
                local v51 = nil
                local v52 = nil
                local v53 = nil
                local v54 = nil
                local v55 = nil
                v12.repair:Play(0.2, nil, 0.7)
                do
                    local l_v45_0, l_v49_0, l_v50_0, l_v51_0, l_v52_0, l_v53_0, l_v54_0, l_v55_0 = v45, v49, v50, v51, v52, v53, v54, v55
                    local function v64() --[[ Line: 165 ]]
                        -- upvalues: l_v45_0 (ref), l_v49_0 (ref), l_v50_0 (ref), l_v51_0 (ref), l_v52_0 (ref), l_v53_0 (ref), l_v54_0 (ref), l_v55_0 (ref), v46 (copy), v12 (ref), l_bind_0 (ref), l_hintText_0 (ref), v22 (ref), l_repairTag_0 (copy), v33 (ref), v32 (ref), v19 (ref), v6 (ref)
                        l_v45_0 = nil
                        l_v49_0:Disconnect()
                        l_v49_0 = nil
                        l_v50_0:Disconnect()
                        l_v50_0 = nil
                        l_v51_0:Disconnect()
                        l_v51_0 = nil
                        l_v52_0:Disconnect()
                        l_v52_0 = nil
                        l_v53_0:Disconnect()
                        l_v53_0 = nil
                        l_v54_0:Disconnect()
                        l_v54_0 = nil
                        l_v55_0:Disconnect()
                        l_v55_0 = nil
                        v46:Destroy()
                        v12.repair:Stop(0.2)
                        l_bind_0.Visible = false
                        l_hintText_0.Visible = false
                        l_bind_0.bind.Size = v22[1]
                        l_bind_0.bind.Position = v22[2]
                        l_repairTag_0.Enabled = false
                        v33 = false
                        v32[1] = nil
                        v19[2].button.ImageColor3 = Color3.fromRGB(255, 255, 255)
                        v6:UnbindAction("repairThisTurret")
                        v6:UnbindAction("removeTurret")
                    end
                    if v1:GetAttribute("currentActiveDevice") ~= "mobile" then
                        l_bind_0.Visible = true
                        if v1:GetAttribute("currentActiveDevice") == "computer" then
                            l_bind_0.bind.Image = "rbxassetid://" .. v16.requestAsset("bindIcons", "click")
                        elseif v1:GetAttribute("currentActiveDevice") == "xbox" then
                            l_bind_0.bind.Image = "rbxassetid://" .. v16.requestAsset("bindIcons", "ButtonY")
                        elseif v1:GetAttribute("currentActiveDevice") == "playstation" then
                            l_bind_0.bind.Image = "rbxassetid://" .. v16.requestAsset("bindIcons", "ButtonTriangle")
                        end
                        l_v49_0 = v0.Button1Down:Connect(function() --[[ Line: 263 ]]
                            -- upvalues: l_v45_0 (ref)
                            l_v45_0("repairThisTurret", Enum.UserInputState.Begin)
                        end)
                        v6:BindActionAtPriority("repairThisTurret", l_v45_0, false, 2004, Enum.KeyCode.ButtonY)
                    else
                        l_hintText_0.Visible = true
                        l_hintText_0.Text = "TAP THE SCREEN TO REPAIR"
                        l_v49_0 = v10.TouchTapInWorld:Connect(function(v65, v66) --[[ Line: 278 ]]
                            -- upvalues: v17 (ref), l_v45_0 (ref)
                            if v17.verifyTap(v65, v66) ~= nil then
                                l_v45_0("repairThisTurret", Enum.UserInputState.Begin)
                            end
                        end)
                    end
                    l_v50_0 = v0.Button1Up:Connect(function() --[[ Line: 292 ]]
                        -- upvalues: l_v45_0 (ref)
                        l_v45_0("repairThisTurret", Enum.UserInputState.End)
                    end)
                    l_v51_0 = l_health_0:GetPropertyChangedSignal("Value"):Connect(function() --[[ Line: 298 ]]
                        -- upvalues: l_health_0 (copy), v64 (ref)
                        if l_health_0.Value >= 100 then
                            v64()
                            v64 = nil
                        end
                    end)
                    l_v52_0 = v9:GetInstanceRemovedSignal("turret"):Connect(function(v67) --[[ Line: 310 ]]
                        -- upvalues: v32 (ref), v64 (ref)
                        if v67 == v32[1] then
                            v64()
                            v64 = nil
                        end
                    end)
                    l_v53_0 = v2:GetPropertyChangedSignal("Value"):Connect(function() --[[ Line: 321 ]]
                        -- upvalues: l_Value_0 (ref), v2 (ref), v64 (ref)
                        if l_Value_0 - v2.Value >= 5 or v2.Value <= 0 then
                            v64()
                            v64 = nil
                        end
                        l_Value_0 = v2.Value
                    end)
                    l_v54_0 = v5.Jumping:Connect(function() --[[ Line: 336 ]]
                        -- upvalues: v64 (ref)
                        v64()
                        v64 = nil
                    end)
                    l_v55_0 = v5.Running:Connect(function() --[[ Line: 344 ]]
                        -- upvalues: v64 (ref)
                        v64()
                        v64 = nil
                    end)
                end
            end
        end
        v25 = v9:GetInstanceAddedSignal("turret"):Connect(function(v69) --[[ Line: 356 ]]
            -- upvalues: v11 (copy), v9 (copy), v31 (ref), v7 (copy), v35 (ref), v33 (ref), v32 (copy), v3 (copy), v4 (copy), v27 (ref), v1 (copy), v16 (copy), v19 (copy), v6 (copy), v68 (copy), v26 (ref), v0 (copy), v28 (ref), v36 (ref)
            local l_health_1 = v69:WaitForChild("settings"):WaitForChild("health")
            local v71 = l_health_1.Value - 10
            local v72 = v11:WaitForChild("repairTag"):Clone()
            local v73 = v11:WaitForChild("bindTag"):Clone()
            local v74 = nil
            local v75 = nil
            v72.Parent = v69
            v73.Parent = v69
            v74 = l_health_1:GetPropertyChangedSignal("Value"):Connect(function() --[[ Line: 381 ]]
                -- upvalues: v71 (ref), l_health_1 (copy), v72 (copy)
                v71 = l_health_1.Value - 10
                if v71 < 0 then
                    v71 = 0
                end
                v72.text.TextColor3 = Color3.fromRGB(255 - v71 * 2.55, v71 * 2.55, 0)
                v72.text.Text = l_health_1.Value .. "%"
            end)
            v75 = v9:GetInstanceRemovedSignal("turret"):Connect(function(v76) --[[ Line: 399 ]]
                -- upvalues: v69 (copy), v75 (ref), v74 (ref), v73 (copy), v72 (copy)
                if v76 == v69 then
                    v75:Disconnect()
                    v75 = nil
                    v74:Disconnect()
                    v74 = nil
                    v73:Destroy()
                    v72:Destroy()
                end
            end)
            if #v9:GetTagged("turret") > 0 and v31 == false then
                v31 = true
                local v77 = nil
                do
                    local l_v77_0 = v77
                    l_v77_0 = v7.RenderStepped:Connect(function() --[[ Line: 430 ]]
                        -- upvalues: v35 (ref), v33 (ref), v32 (ref), v9 (ref), v3 (ref), v4 (ref), v27 (ref), v1 (ref), v16 (ref), v19 (ref), v6 (ref), v68 (ref), v26 (ref), v0 (ref), v28 (ref), v7 (ref), v36 (ref), l_v77_0 (ref)
                        if v35 == false and v33 == false and v32[1] == nil then
                            if v9:HasTag(v3, "alive") then
                                v35 = true
                                v32[2] = 8
                                for _, v80 in pairs(v9:GetTagged("turret")) do
                                    local l_base_0 = v80:WaitForChild("base")
                                    local l_Magnitude_0 = (v4.Position - l_base_0.Position).Magnitude
                                    if l_Magnitude_0 < v32[2] then
                                        v32[1] = v80
                                        v32[2] = l_Magnitude_0
                                    end
                                end
                                if v32[1] ~= nil and v27 == nil then
                                    if v1:GetAttribute("currentActiveDevice") == "computer" then
                                        v32[1].bindTag.bind.Image = "rbxassetid://" .. v16.requestAsset("bindIcons", "click")
                                        v32[1].bindTag.bind.Rotation = 0
                                    elseif v1:GetAttribute("currentActiveDevice") == "xbox" then
                                        v32[1].bindTag.bind.Image = "rbxassetid://" .. v16.requestAsset("bindIcons", "ButtonY")
                                        v32[1].bindTag.bind.Rotation = 0
                                    elseif v1:GetAttribute("currentActiveDevice") == "playstation" then
                                        v32[1].bindTag.bind.Image = "rbxassetid://" .. v16.requestAsset("bindIcons", "ButtonTriangle")
                                        v32[1].bindTag.bind.Rotation = 0
                                    elseif v1:GetAttribute("currentActiveDevice") == "mobile" then
                                        v32[1].bindTag.bind.Image = "rbxassetid://" .. 4987471241
                                        v32[1].bindTag.bind.Rotation = 180
                                    end
                                    v32[1].bindTag.Enabled = true
                                    if v1:GetAttribute("currentActiveDevice") == "mobile" then
                                        v19[1].Visible = true
                                    end
                                    v6:BindActionAtPriority("repairTurret", v68, false, 2003, Enum.KeyCode.ButtonY)
                                    if v1:GetAttribute("currentActiveDevice") == "computer" then
                                        v26 = v0.Button1Down:Connect(function() --[[ Line: 510 ]]
                                            -- upvalues: v68 (ref)
                                            v68("repairTurret", Enum.UserInputState.Begin)
                                        end)
                                    elseif v1:GetAttribute("currentActiveDevice") == "mobile" then
                                        v26 = v19[2].button.MouseButton1Click:Connect(function() --[[ Line: 519 ]]
                                            -- upvalues: v68 (ref)
                                            v68("repairTurret", Enum.UserInputState.Begin)
                                        end)
                                    end
                                    local v83 = false
                                    do
                                        local l_v83_0 = v83
                                        v28 = v32[1]:GetPropertyChangedSignal("Parent"):Connect(function() --[[ Line: 529 ]]
                                            -- upvalues: l_v83_0 (ref)
                                            l_v83_0 = true
                                        end)
                                        v27 = v7.RenderStepped:Connect(function() --[[ Line: 536 ]]
                                            -- upvalues: v36 (ref), v32 (ref), v4 (ref), l_v83_0 (ref), v1 (ref), v9 (ref), v3 (ref), v27 (ref), v28 (ref), v26 (ref), v19 (ref)
                                            if v36 == false then
                                                v36 = true
                                                if v32[1] ~= nil then
                                                    local l_base_1 = v32[1]:FindFirstChild("base")
                                                    if l_base_1 ~= nil then
                                                        local l_Magnitude_1 = (v4.Position - l_base_1.Position).Magnitude
                                                        if l_Magnitude_1 > 8 then
                                                            l_v83_0 = true
                                                        elseif v1:GetAttribute("isDowned") == true then
                                                            l_v83_0 = true
                                                        elseif v1:GetAttribute("isDead") == true then
                                                            l_v83_0 = true
                                                        elseif v9:HasTag(v3, "exe") then
                                                            l_v83_0 = true
                                                        end
                                                        if l_v83_0 == false then
                                                            for _, v88 in pairs(v9:GetTagged("turret")) do
                                                                if v88 ~= v32[1] then
                                                                    local l_base_2 = v88:WaitForChild("base")
                                                                    if (v4.Position - l_base_2.Position).Magnitude < l_Magnitude_1 then
                                                                        l_v83_0 = true
                                                                    end
                                                                end
                                                            end
                                                        end
                                                    else
                                                        l_v83_0 = true
                                                    end
                                                else
                                                    l_v83_0 = true
                                                end
                                                if l_v83_0 == true then
                                                    v27:Disconnect()
                                                    v27 = nil
                                                    v28:Disconnect()
                                                    v28 = nil
                                                    if v26 ~= nil then
                                                        v26:Disconnect()
                                                        v26 = nil
                                                    end
                                                    v19[1].Visible = false
                                                    if v32[1] ~= nil then
                                                        local l_bindTag_0 = v32[1]:FindFirstChild("bindTag")
                                                        if l_bindTag_0 ~= nil then
                                                            l_bindTag_0.Enabled = false
                                                        end
                                                    end
                                                    v32[1] = nil
                                                end
                                                task.wait(0.05)
                                                v36 = false
                                            end
                                        end)
                                    end
                                end
                                task.wait(0.05)
                                v35 = false
                                return
                            elseif v9:HasTag(v3, "dead") then
                                l_v77_0:Disconnect()
                                l_v77_0 = nil
                            end
                        end
                    end)
                end
            end
        end)
        v29 = v1:GetAttributeChangedSignal("isDead"):Connect(function() --[[ Line: 682 ]]
            -- upvalues: v1 (copy), v29 (ref), v25 (ref), v6 (copy)
            if v1:GetAttribute("isDead") == true then
                v29:Disconnect()
                v29 = nil
                v25:Disconnect()
                v25 = nil
                v6:UnbindAction("repairTurret")
                v6:UnbindAction("repairThisTurret")
                v6:UnbindAction("removeTurret")
            end
        end)
        v30 = v5.Died:Connect(function() --[[ Line: 707 ]]
            -- upvalues: v6 (copy)
            v6:UnbindAction("repairTurret")
            v6:UnbindAction("repairThisTurret")
        end)
    end
}