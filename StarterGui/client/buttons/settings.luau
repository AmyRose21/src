-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

return {
    setSettingsStuff = function(v0, vHumanoid, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13) --[[ Line: 3 ]] --[[ Name: setSettingsStuff ]]
        -- [FIX] Limpieza preventiva inmediata
        v7:UnbindAction("settings")

        local l_list_0 = v4.list
        local l_reset_0 = v13.reset
        local l_changeType_0 = v13.changeType
        local v17 = nil
        local v18 = nil
        local v19 = nil
        local v20 = {}
        local v21 = nil
        local v22 = nil
        local v23 = nil
        local v24 = nil
        local function v27(v25, v26) --[[ Line: 30 ]]
            if v25.ClassName == "TextButton" then
                if v26 == true then
                    v25.BackgroundColor3 = Color3.fromRGB(0, 170, 0)
                    v25.BorderColor3 = Color3.fromRGB(0, 85, 0)
                    v25.TextColor3 = Color3.fromRGB(0, 255, 0)
                    v25.Text = "ON"
                    return
                                end
                                v25.BackgroundColor3 = Color3.fromRGB(170, 0, 0)
                                v25.BorderColor3 = Color3.fromRGB(85, 0, 0)
                                v25.TextColor3 = Color3.fromRGB(255, 0, 0)
                                v25.Text = "OFF"
            end
        end
        local function v30(v28, v29) --[[ Line: 60 ]]
            -- upvalues: v2 (copy), v3 (copy), v4 (copy), v13 (copy)
            if v28 == "settings" and v29 == Enum.UserInputState.Begin then
                v2.activateButton(v3)
                v2.enableButton(v3)
                if v4.Visible == true then
                    v4.Visible = false
                    v3.ImageColor3 = Color3.fromRGB(255, 255, 255)
                    v13.Visible = false
                    return
                                end
                                v3.ImageColor3 = Color3.fromRGB(255, 255, 0)
                                v4.Visible = true
            end
        end
        local function v40(v31, v32, v33, v34, v35, v36) --[[ Line: 89 ]]
            -- upvalues: v8 (copy)
            local v37 = v8:GetMouseLocation() - v32.AbsolutePosition
            if v36 == nil then
                v36 = math.clamp(v37.X / v32.AbsoluteSize.X, 0, 1)
            end
            local serek = v36 - 0.08
                        local v39 = math.round(serek * 100 + 8)
                        v31.Position = UDim2.new(serek, 0, v31.Position.Y.Scale, 0)
            v33.Size = UDim2.new(- -(v39 / 100), 0, 1, 0)
            v34.Text = v39 .. "%"
            if v35 ~= nil then
                v35.Volume = v39 / 100
            end
            return v39
        end
        local function v54(v41, v42, v43, v44, v45, v46) --[[ Line: 131 ]]
            -- upvalues: v17 (ref), v19 (ref), v18 (ref), v12 (copy), v8 (copy), v40 (copy)
            local v47 = false
            local v48 = 50
            local v49 = nil
            local v50 = nil
            local v51 = nil
            v49 = v42.InputBegan:Connect(function(v52) --[[ Line: 146 ]]
                -- upvalues: v47 (ref), v42 (copy), v17 (ref), v19 (ref), v18 (ref), v51 (ref), v12 (ref), v41 (copy), v48 (ref)
                if (v52.UserInputType == Enum.UserInputType.MouseButton1 or v52.UserInputType == Enum.UserInputType.Touch) and v47 == false and v52.UserInputState == Enum.UserInputState.Begin then
                    v47 = true
                    v42.ImageColor3 = Color3.fromRGB(255, 100, 0)
                    v17 = v52.Position
                    v19 = v42.Position
                    v18 = v42
                    v51 = v52.Changed:Connect(function() --[[ Line: 168 ]]
                        -- upvalues: v52 (copy), v51 (ref), v47 (ref), v42 (ref), v12 (ref), v41 (ref), v48 (ref)
                        if v52.UserInputState == Enum.UserInputState.End then
                            v51:Disconnect()
                            v51 = nil
                            v47 = false
                            v42.ImageColor3 = Color3.fromRGB(255, 255, 0)
                            v12:FireServer("setSettingState", v41.Name, {
                                v48
                            })
                        end
                    end)
                end
            end)
            v50 = v8.InputChanged:Connect(function(v53) --[[ Line: 193 ]]
                -- upvalues: v47 (ref), v48 (ref), v40 (ref), v42 (copy), v43 (copy), v44 (copy), v45 (copy), v46 (copy)
                if (v53.UserInputType == Enum.UserInputType.MouseMovement or v53.UserInputType == Enum.UserInputType.Gamepad1 or v53.UserInputType == Enum.UserInputType.Touch) and v47 == true then
                    v48 = v40(v42, v43, v44, v45, v46)
                end
            end)
        end
        local function v83(v55, v56) --[[ Line: 207 ]]
            -- upvalues: v20 (copy), v9 (copy), v13 (copy), v12 (copy), v8 (copy), l_changeType_0 (copy)
            local v57 = nil
            local v58 = nil
            local v59 = nil
            local l_Parent_0 = v55.Parent
            local v61 = nil
            local v62 = nil
            local v63 = nil
            local v64 = nil
            local v65 = false
                        local function updateButtonPosition(v66, _) --[[ Line: 231 ]] --[[ Name: updateButtonPosition ]]
                -- upvalues: v61 (ref), v62 (ref), v64 (ref)
                local v68 = v66.Position - v61
                v64.Position = UDim2.new(v62.X.Scale, v62.X.Offset + v68.X, v62.Y.Scale, v62.Y.Offset + v68.Y)
            end
                        local function updateButtonSize(v70) --[[ Line: 243 ]] --[[ Name: updateButtonSize ]]
                -- upvalues: v61 (ref), v63 (ref), v64 (ref)
                local v71 = v70.Position - v61
                v64.Size = UDim2.new(v63.X.Scale, v63.X.Offset + v71.X, v63.Y.Scale, v63.Y.Offset + v71.Y)
            end
            if v56:FindFirstChild(l_Parent_0.Name) then
                local l_Position_0 = l_Parent_0.Position
                local l_Size_0 = l_Parent_0.Size
                local v75 = v56[l_Parent_0.Name]
                local v76 = string.split(v75.Value, ",")
                table.insert(v20, {
                    l_Parent_0.Name, 
                    l_Position_0, 
                    l_Size_0
                })
                if v75 ~= "" and #v76 == 8 then
                    l_Parent_0.Position = UDim2.new(v76[1], v76[2], v76[3], v76[4])
                    l_Parent_0.Size = UDim2.new(v76[5], v76[6], v76[7], v76[8])
                    v9.updateMobileButtonsData(v13)
                end
            end
            v57 = v55.InputBegan:Connect(function(v77) --[[ Line: 287 ]]
                -- upvalues: v65 (ref), v55 (copy), v61 (ref), v62 (ref), v63 (ref), v64 (ref), v59 (ref), v9 (ref), v13 (ref), v12 (ref)
                if (v77.UserInputType == Enum.UserInputType.MouseButton1 or v77.UserInputType == Enum.UserInputType.Touch) and v65 == false and v77.UserInputState == Enum.UserInputState.Begin then
                    v65 = true
                    v55.ImageColor3 = Color3.fromRGB(0, 255, 0)
                    v61 = v77.Position
                    v62 = v55.Parent.Position
                    v63 = v55.Parent.Size
                    v64 = v55.Parent
                    v59 = v77.Changed:Connect(function() --[[ Line: 311 ]]
                        -- upvalues: v77 (copy), v59 (ref), v65 (ref), v55 (ref), v9 (ref), v13 (ref), v12 (ref)
                        if v77.UserInputState == Enum.UserInputState.End then
                            v59:Disconnect()
                            v59 = nil
                            v65 = false
                            v55.ImageColor3 = Color3.fromRGB(255, 255, 255)
                            v9.updateMobileButtonsData(v13)
                            local l_Position_1 = v55.Parent.Position
                            local l_Size_1 = v55.Parent.Size
                            v12:FireServer("setSettingState", v55.Parent.Name, {
                                l_Position_1.X.Scale, 
                                l_Position_1.X.Offset, 
                                l_Position_1.Y.Scale, 
                                l_Position_1.Y.Offset, 
                                l_Size_1.X.Scale, 
                                l_Size_1.X.Offset, 
                                l_Size_1.Y.Scale, 
                                l_Size_1.Y.Offset
                            })
                        end
                    end)
                end
            end)
            v58 = v8.InputChanged:Connect(function(v80) --[[ Line: 361 ]]
                -- upvalues: v65 (ref), l_changeType_0 (ref), v61 (ref), v62 (ref), v64 (ref), v63 (ref)
                if (v80.UserInputType == Enum.UserInputType.MouseMovement or v80.UserInputType == Enum.UserInputType.Touch) and v65 == true then
                    if l_changeType_0.Text == "CHANGE POSITION" then
                                                updateButtonPosition(v80)
                                                return
                                        end
                    if l_changeType_0.Text == "CHANGE SIZE" then
                                                updateButtonSize(v80)
                    end
                end
            end)
        end
        local function v84() --[[ Line: 385 ]]
            -- upvalues: v5 (copy), v0 (copy), v3 (copy), v9 (copy), v21 (ref), v30 (copy), v7 (copy), v4 (copy), v13 (copy)
            if v5.Visible == true then
                if v0:GetAttribute("currentActiveDevice") == "computer" then
                    v3.bind.Visible = true
                    v3.bind.Image = "rbxassetid://" .. v9.requestAsset("bindIcons", "F")
                elseif v0:GetAttribute("currentActiveDevice") == "xbox" then
                    v3.bind.Visible = true
                    v3.bind.Image = "rbxassetid://" .. v9.requestAsset("bindIcons", "ButtonB")
                elseif v0:GetAttribute("currentActiveDevice") == "playstation" then
                    v3.bind.Visible = true
                    v3.bind.Image = "rbxassetid://" .. v9.requestAsset("bindIcons", "ButtonCircle")
                elseif v0:GetAttribute("currentActiveDevice") == "mobile" then
                    v3.bind.Visible = false
                end
                v21 = v3.MouseButton1Click:Connect(function() --[[ Line: 418 ]]
                    -- upvalues: v30 (ref)
                    v30("settings", Enum.UserInputState.Begin)
                end)
                v7:BindAction("settings", v30, false, Enum.KeyCode.F, Enum.KeyCode.ButtonB)
                return
                        end
                        if v21 ~= nil then
                                v21:Disconnect()
                                v21 = nil
                        end
                        v4.Visible = false
                        v13.Visible = false
                        v7:UnbindAction("settings")
        end
        for _, v86 in pairs(l_list_0:GetChildren()) do
            if v86.ClassName == "Frame" then
                for _, v88 in pairs(v86:GetDescendants()) do
                    if v88.ClassName == "TextButton" or v88.ClassName == "ImageButton" then
                        local v89 = v10:WaitForChild(v86.Name)
                        -- ============================================================
                        -- [OM CAMERA] Reemplazar el toggle "RUNNING BOBBLE" por "OM CAMERA"
                        -- ============================================================
                        if v86.Name == "runningBobble" then
                            -- [FIX] Usar WaitForChild en vez de FindFirstChild: el servidor crea
                            -- el BoolValue omCamera de forma asincrona en joined.server.luau.
                            local omCamVal = v10:WaitForChild("omCamera", 10)
                            if omCamVal and omCamVal:IsA("BoolValue") then
                                v89 = omCamVal
                            end
                            -- Cambiar visualmente el label
                            for _, desc in ipairs(v86:GetDescendants()) do
                                if desc:IsA("TextLabel") then
                                    local txt = string.upper(desc.Text or "")
                                    if string.find(txt, "RUNNING") and string.find(txt, "BOBBLE") then
                                        desc.Text = "OM CAMERA"
                                        break
                                    end
                                end
                            end
                        end
                        -- ============================================================
                        local v90 = nil
                        local v91 = nil
                        local v92 = nil
                        local v93 = nil
                        if v86.Name == "musicVolume" or v86.Name == "sfxVolume" then
                            local l_bar_0 = v86.slider.bar
                            local l_progress_0 = l_bar_0.progress
                            local l_volume_0 = v86.volume
                            local v97 = nil
                            if v86.Name == "musicVolume" then
                                v97 = v6.mainSounds
                            elseif v86.Name == "sfxVolume" then
                                v97 = v6.soundEffects
                            end
                            l_volume_0.Text = v89.Value .. "%"
                            v40(v88, l_bar_0, l_progress_0, l_volume_0, v97, v89.Value / 100)
                            v54(v89, v88, l_bar_0, l_progress_0, l_volume_0, v97)
                        elseif v86.Name == "mobileButtons" then
                            local v98 = 0
                            for _, v100 in pairs(v13:GetChildren()) do
                                if v100.ClassName == "Frame" and v100.Name ~= "templateButton" then
                                    v98 = v98 + 1
                                    v83(v100.button, v89)
                                end
                            end
                            if v98 <= 0 then
                                v88.Text = "DISABLED"
                                v88.TextColor3 = Color3.fromRGB(200, 200, 200)
                                v88.BackgroundColor3 = Color3.fromRGB(150, 150, 150)
                                v88.BorderColor3 = Color3.fromRGB(90, 90, 90)
                                                        end
                                                        v92 = v13.ChildAdded:Connect(function(v102) --[[ Line: 537 ]]
                                                                -- upvalues: v86 (copy), v98 (ref), v83 (copy), v88 (copy)
                                                                if v86.ClassName == "Frame" and v86.Name ~= "templateButton" then
                                                                        v98 = v98 + 1
                                                                        v83(v102.button)
                                                                        v88.Text = "CUSTOMIZE"
                                                                        v88.TextColor3 = Color3.fromRGB(255, 255, 0)
                                                                        v88.BackgroundColor3 = Color3.fromRGB(255, 170, 0)
                                                                        v88.BorderColor3 = Color3.fromRGB(170, 85, 0)
                                                                end
                                                        end)
                                                        v90 = v88.MouseButton1Click:Connect(function() --[[ Line: 560 ]]
                                                                -- upvalues: v98 (ref), v11 (copy), v13 (copy)
                                                                if v98 > 0 then
                                                                        v11.buttonClick:Play()
                                                                        if v13.Visible == false then
                                                                                v13.Visible = true
                                                                                return
                                                                        end
                                                                        v13.Visible = false
                                                                        return
                                                                end
                                                                v11.locked:Play()
                                                                return
                                                        end)
                                                        v93 = l_changeType_0.MouseButton1Click:Connect(function() --[[ Line: 585 ]]
                                                                -- upvalues: l_changeType_0 (copy)
                                                                if l_changeType_0.Text == "CHANGE POSITION" then
                                                                        l_changeType_0.Text = "CHANGE SIZE"
                                                                        return
                                                                end
                                                                if l_changeType_0.Text == "CHANGE SIZE" then
                                                                        l_changeType_0.Text = "CHANGE POSITION"
                                                                end
                                                        end)
                        else
                            v90 = v88.MouseButton1Click:Connect(function() --[[ Line: 602 ]]
                                -- upvalues: v11 (copy), v89 (copy), v12 (copy)
                                v11.buttonClick:Play()
                                if v89.Value == false then
                                    v12:FireServer("setSettingState", v89.Name, {
                                        true
                                    })
                                    return
                                                                end
                                                                v12:FireServer("setSettingState", v89.Name, {
                                                                        false
                                                                })
                            end)
                            v27(v88, v89.Value)
                            v91 = v89:GetPropertyChangedSignal("Value"):Connect(function() --[[ Line: 624 ]]
                                -- upvalues: v27 (copy), v88 (copy), v89 (copy)
                                v27(v88, v89.Value)
                            end)
                        end
                    end
                end
            end
        end
        v22 = l_reset_0.MouseButton1Click:Connect(function() --[[ Line: 636 ]]
            -- upvalues: v11 (copy), v13 (copy), v20 (copy), v12 (copy), v9 (copy)
            v11.buttonClick:Play()
            for _, v104 in pairs(v13:GetChildren()) do
                if v104.ClassName == "Frame" then
                    for _, v106 in pairs(v20) do
                        if v104.Name == v106[1] then
                            v104.Position = v106[2]
                            v104.Size = v106[3]
                            local l_Position_2 = v104.Position
                            local l_Size_2 = v104.Size
                            v12:FireServer("setSettingState", v104.Name, {
                                l_Position_2.X.Scale, 
                                l_Position_2.X.Offset, 
                                l_Position_2.Y.Scale, 
                                l_Position_2.Y.Offset, 
                                l_Size_2.X.Scale, 
                                l_Size_2.X.Offset, 
                                l_Size_2.Y.Scale, 
                                l_Size_2.Y.Offset
                            })
                            v9.updateMobileButtonsData(v13)
                        end
                    end
                end
            end
        end)
        
        -- [FIX] Limpieza de conexiones al morir
        if vHumanoid then
            vHumanoid.Died:Connect(function()
                v7:UnbindAction("settings")
                if v21 then v21:Disconnect() v21 = nil end
                if v22 then v22:Disconnect() v22 = nil end
                if v23 then v23:Disconnect() v23 = nil end
                if v24 then v24:Disconnect() v24 = nil end
            end)
        end

        v23 = v5:GetPropertyChangedSignal("Visible"):Connect(v84)
        v24 = v0:GetAttributeChangedSignal("currentActiveDevice"):Connect(v84)
        v84()
    end
}