-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local v0 = {}
v0.setGlide = function(v1, v2, _, v4, v5, v6, _, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, _, v19) --[[ Line: 3 ]] --[[ Name: setGlide ]]
    -- upvalues: v0 (copy)
    local l_bar_0 = v17:WaitForChild("bar")
    local l_bar_1 = l_bar_0.bar
    local l_mobileTip_0 = l_bar_0.mobileTip
    local l_charge_0 = l_bar_1.charge
    local l_bind_0 = l_bar_0.bind
    local l_stains_0 = l_bar_0.stains
    local l_Size_0 = l_bind_0.Size
    local l_Position_0 = l_bind_0.Position
    local v28 = nil
    local v29 = 100
    local v30 = false
    local v31 = TweenInfo.new(0.15, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
    local v32 = TweenInfo.new(0.05, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
    local v33 = nil
    local v34 = v8:Create(l_bind_0, v32, {
        Position = l_Position_0, 
        Size = l_Size_0
    })
    local v35 = nil
    local v36 = nil
    
    -- [FIX] State tracker to prevent race conditions
    local isGliding = false

    local function v40(v37, v38) --[[ Line: 47 ]] --[[ Name: flyBind ]]
        -- upvalues: v29 (ref), v5 (copy), v34 (copy), l_bind_0 (copy), v16 (copy)
        if v37 == "fly" and v29 > 0 and v5:FindFirstChild("glideBoost") then
            local l_glideBoost_0 = v5.glideBoost
            if v38 == Enum.UserInputState.Begin then
                v34:Cancel()
                l_bind_0.Position = UDim2.new(0.208, 0, -0.5, 0)
                l_bind_0.Size = UDim2.new(0.574, 0, 1.914, 0)
				-- [MODIFICACIÓN SUPER] Buff de Ascenso
                local char = v5 and v5.Parent -- Aseguramos leer el personaje directamente
                local isSuper = char and (char:GetAttribute("IsSuperForm") == true)
                local ascendSpeed = isSuper and 6 or 3
				
                l_glideBoost_0.VectorVelocity = Vector3.new(0, ascendSpeed, 0)
                
                v16.glide:Stop(0.4) 
                v16.glideUpwards:Play(0.4, nil, 1.2)
                return
            elseif v38 == Enum.UserInputState.End then
                v34:Play()
                v5.glideBoost.VectorVelocity = Vector3.new(0, -5, 0)
                
                v16.glide:Play(0.5, nil, 1.2)
                v16.glideUpwards:Stop(0.5)
            end
        end
    end

    v0.glide = function(v41) --[[ Line: 94 ]] --[[ Name: glide ]]
        -- upvalues: v4 (copy), v5 (copy), v0 (ref), v19 (copy), v13 (copy), v16 (copy), v14 (copy)
        if v41 == Enum.UserInputState.Begin and v4.FloorMaterial == Enum.Material.Air then
            if v5:FindFirstChild("glideBoost") then
                v0.cancelGlide()
                return
            end

            if v19.checkForCooldowns(v13, "tailsGlideCooldown") == false then
                if not v16.repair.IsPlaying then
                    v0.callGlide()
                    v19.secureLocalCooldowns(v13, "tailsGlideCooldown")
                    v14:FireServer("glide")
                end
            end
        end
    end

    v0.callGlide = function() --[[ Line: 122 ]] --[[ Name: callGlide ]]
        -- upvalues: v4 (copy), v5 (copy), v12 (copy), v28 (ref), v2 (copy), v16 (copy), v9 (copy), v40 (copy), l_bar_0 (copy), l_charge_0 (copy), v1 (copy), l_bind_0 (copy), l_stains_0 (copy), v6 (copy), l_mobileTip_0 (copy), l_Position_0 (copy), l_Size_0 (copy), v15 (copy), v35 (ref), v10 (copy), v30 (ref), v29 (ref), v33 (ref), v8 (copy), v31 (copy), v14 (copy), v0 (ref), v19 (copy), v11 (copy)
        if v4.FloorMaterial == Enum.Material.Air and v5:FindFirstChild("glideBoost") == nil then
            
            isGliding = true -- [FIX] Set active state

            local l_LinearVelocity_0 = Instance.new("LinearVelocity")
            local l_Value_0 = v12.Value
            local v44 = nil
            local v45 = nil
            local v46 = nil
            local v47 = nil
            local v48 = nil
            local v49 = nil
            local v50 = nil
            local v51 = nil
            v28 = v2.getJumpButton()
            v16.glide:Play(0.7, nil, 1.2)
            v9:BindActionAtPriority("fly", v40, false, 2002, Enum.KeyCode.Space, Enum.KeyCode.ButtonA)
            if v28 ~= nil then
                v28.Visible = true
                v28.icon.ImageColor3 = Color3.fromRGB(0, 255, 0)
                v44 = v28:GetPropertyChangedSignal("Visible"):Connect(function() --[[ Line: 166 ]]
                    -- upvalues: v28 (ref)
                    if v28.Visible == false then
                        v28.Visible = true
                    end
                end)
                --[FIX MÓVIL/IPAD] Candado de input para evitar el "doble-disparo" (Touch + MouseButton1 simultáneo)
                local activeTouch = nil
                v45 = v28.InputBegan:Connect(function(input) 
                    if activeTouch then return end -- Si ya hay un toque registrado, ignora el clon fantasma
                    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
                        activeTouch = input
                        v40("fly", Enum.UserInputState.Begin)
                    end
                end)
                v46 = v28.InputEnded:Connect(function(input) 
                    if input == activeTouch then -- Solo bajamos si soltamos el MISMO dedo/clic que inició el vuelo
                        activeTouch = nil
                        v40("fly", Enum.UserInputState.End)
                    end
                end)
            end
            l_LinearVelocity_0.Name = "glideBoost"
            l_LinearVelocity_0.VectorVelocity = Vector3.new(0, -5, 0)
            l_LinearVelocity_0.Attachment0 = v5:FindFirstChildOfClass("Attachment")
            l_LinearVelocity_0.ForceLimitMode = Enum.ForceLimitMode.PerAxis
            l_LinearVelocity_0.MaxAxesForce = Vector3.new(0, 50000, 0) -- Fuerza aumentada para garantizar vuelo
            l_LinearVelocity_0.Parent = v5
            l_bar_0.Visible = true
            l_charge_0.Position = UDim2.new(0, 0, 0, 0)
            if v1:GetAttribute("currentActiveDevice") == "computer" then
                l_bind_0.Visible = true
                l_stains_0.Visible = true
                l_bind_0.Image = "rbxassetid://" .. v6.requestAsset("bindIcons", "space")
            elseif v1:GetAttribute("currentActiveDevice") == "xbox" or v1:GetAttribute("currentActiveDevice") == "playstation" then
                l_bind_0.Visible = true
                l_stains_0.Visible = true
                if v1:GetAttribute("currentActiveDevice") == "xbox" then
                    l_bind_0.Image = "rbxassetid://" .. v6.requestAsset("bindIcons", "ButtonA")
                elseif v1:GetAttribute("currentActiveDevice") == "playstation" then
                    l_bind_0.Image = "rbxassetid://" .. v6.requestAsset("bindIcons", "ButtonCross")
                end
            else
                l_bind_0.Visible = false
                l_stains_0.Visible = false
                l_mobileTip_0.Visible = true
                l_mobileTip_0.Text = "TAP THE JUMP BUTTON TO FLY"
            end
            l_bind_0.Position = l_Position_0
            l_bind_0.Size = l_Size_0
            v15.glide[1]:SetAttribute("active", true)
            v35 = v10.Stepped:Connect(function() --[[ Line: 255 ]]
                -- upvalues: v30 (ref), v29 (ref), v16 (ref), v33 (ref), v8 (ref), l_charge_0 (ref), v31 (ref), v35 (ref), v28 (ref), v2 (ref), l_bar_0 (ref), v14 (ref), l_LinearVelocity_0 (copy)
                if v30 == false then
                    v30 = true
                    if v29 > 0 then
                        if v16.glideUpwards.IsPlaying then
                            v29 = v29 - 1.5
                        else
                            v29 = v29 - 0.45
                        end
                        v33 = v8:Create(l_charge_0, v31, {
                            Position = UDim2.new(-(-(v29 / 100) + 1), 0, 0, 0)
                        })
                        v33:Play()
                    else
                        v35:Disconnect()
                        v35 = nil
                        v28 = v2.getJumpButton()
                        if v28 ~= nil then
                            v28.icon.ImageColor3 = Color3.fromRGB(255, 255, 255)
                        end
                        v29 = 0
                        l_bar_0.Visible = false
                        v16.glideUpwards:Stop(0.1)
                        v16.glide:Play(0.1, nil, 0.7)
                        v14:FireServer("tiredGlide")
                        l_LinearVelocity_0.VectorVelocity = Vector3.new(0, -15, 0)
                    end
                    task.wait(0.09)
                    v30 = false
                end
            end)
            v47 = v5.ChildAdded:Connect(function(v52) --[[ Line: 321 ]]
                -- upvalues: l_LinearVelocity_0 (copy)
                if v52.Name == "springBoost" then
                    l_LinearVelocity_0:Destroy()
                end
            end)
            do
                local l_l_Value_0_0, l_v44_0, l_v45_0, l_v46_0, l_v47_0, l_v48_0, l_v49_0, l_v50_0 = l_Value_0, v44, v45, v46, v47, v48, v49, v50
                l_v48_0 = v12:GetPropertyChangedSignal("Value"):Connect(function() --[[ Line: 331 ]]
                    -- upvalues: l_l_Value_0_0 (ref), v12 (ref), l_LinearVelocity_0 (copy)
                    if l_l_Value_0_0 - v12.Value >= 15 then
                        l_LinearVelocity_0:Destroy()
                    end
                    l_l_Value_0_0 = v12.Value
                end)
                l_v49_0 = v4:GetPropertyChangedSignal("FloorMaterial"):Connect(function() --[[ Line: 348 ]]
                    -- upvalues: v4 (ref), l_LinearVelocity_0 (copy)
                    if v4.FloorMaterial ~= Enum.Material.Air then
                        -- [FIX] Ensure cancellation is called explicitly on landing
                        v0.cancelGlide()
                    end
                end)
                l_v50_0 = l_LinearVelocity_0.Destroying:Connect(function() --[[ Line: 358 ]]
                    -- upvalues: v0 (ref), v14 (ref), v15 (ref), l_bar_0 (ref), v29 (ref), v19 (ref), l_v50_0 (ref), l_v47_0 (ref), l_v49_0 (ref), v35 (ref), l_v45_0 (ref), l_v46_0 (ref), l_v44_0 (ref), l_v48_0 (ref), v16 (ref), v9 (ref)
                    v0.cancelGlide()
                    v15.glide[1]:SetAttribute("active", false)
                    l_bar_0.Visible = false
                    v29 = 100
                    v19.disconnectStuff({
                        l_v50_0, 
                        l_v47_0, 
                        l_v49_0, 
                        v35, 
                        l_v45_0, 
                        l_v46_0, 
                        l_v44_0, 
                        l_v48_0
                    })
                    v16.glide:Stop(0.5)
                    v16.glideUpwards:Stop(0.5)
                    v9:UnbindAction("fly")
                end)
                v51 = v11.ChildAdded:Connect(function(v61) --[[ Line: 388 ]]
                    -- upvalues: l_LinearVelocity_0 (copy)
                    if v61.Name == "grabbed" then
                        l_LinearVelocity_0:Destroy()
                    end
                end)
            end
        end
    end

    v0.cancelGlide = function() --[[ Line: 400 ]] --[[ Name: cancelGlide ]]
        -- upvalues: v28 (ref), v2 (copy), l_mobileTip_0 (copy), v14 (copy), v5 (copy), l_bind_0 (copy), l_Position_0 (copy), l_Size_0 (copy)
        
        -- [FIX] Check state to prevent double firing
        if not isGliding then return end
        isGliding = false

        v28 = v2.getJumpButton()
        if v28 ~= nil then
            v28.icon.ImageColor3 = Color3.fromRGB(255, 255, 255)
        end
        l_mobileTip_0.Visible = false
        
        -- Send refund request to server with current energy
        v14:FireServer("cancelGlide", v29)

        if v5:FindFirstChild("glideBoost") then
            v5.glideBoost:Destroy()
        end
        l_bind_0.Position = l_Position_0
        l_bind_0.Size = l_Size_0
    end
    
    v36 = v4.Died:Connect(function() --[[ Line: 431 ]]
        -- upvalues: v9 (copy)
        v9:UnbindAction("fly")
        isGliding = false
    end)
end
return v0