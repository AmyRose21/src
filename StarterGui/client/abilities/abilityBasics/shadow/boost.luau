-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local v0 = {}
v0.setBoost = function(v1, _, v3, v4, v5, v6, _, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18) --[[ Line: 3 ]] --[[ Name: setBoost ]]
    -- upvalues: v0 (copy)
    local v19 = false
    local v20 = false
    local v21 = nil
    local v22 = nil
    local v23 = nil
    local l_bind_0 = v17:WaitForChild("bind")
    v0.boost = function(v25) --[[ Line: 25 ]] --[[ Name: boost ]]
        -- upvalues: v11 (copy), v13 (copy), v14 (copy), v0 (ref), v16 (copy)
        if v25 == Enum.UserInputState.Begin and v11.checkForCooldowns(v13, "shadowBoostCooldown") == false and v14.homingAttack[1]:GetAttribute("active") == false then
            v0.callBoost()
            v11.secureLocalCooldowns(v13, "shadowBoostCooldown")
            v16:FireServer("boost")
        end
    end
    local function v29(v26, v27) --[[ Line: 44 ]] --[[ Name: forceLand ]]
        -- upvalues: v4 (copy), v19 (ref), v8 (copy), v22 (ref), v15 (copy), v9 (copy), l_bind_0 (copy), v16 (copy)
        if v26 == "forceLand" and v27 == Enum.UserInputState.Begin and v4:FindFirstChild("boost") and v19 == false then
            v8:UnbindAction("forceLand")
            if v22 ~= nil then
                v22:Disconnect()
                v22 = nil
            end
            v15.boostLanding:Play(0.1)
            v15.boost:Stop(0.1)
            local v28 = v9.getJumpButton()
            if v28 ~= nil then
                v28.icon.ImageColor3 = Color3.fromRGB(255, 255, 255)
            end
            l_bind_0.Visible = false
            v19 = true
            v16:FireServer("boostState", "landing")
            v4.boost.VectorVelocity = Vector3.new(0, -150, 0, 0)
        end
    end
    v0.callBoost = function() --[[ Line: 94 ]] --[[ Name: callBoost ]]
        -- upvalues: v9 (copy), v4 (copy), v14 (copy), v15 (copy), v12 (copy), v23 (ref), v5 (copy), v19 (ref), v20 (ref), v3 (copy), l_bind_0 (copy), v10 (copy), v22 (ref), v29 (copy), v8 (copy), v16 (copy), v18 (copy), v1 (copy), v6 (copy)
        local v30 = v9.getJumpButton()
        local v31 = 25
        local l_LinearVelocity_0 = Instance.new("LinearVelocity")
        local l_LookVector_0 = v4.CFrame.LookVector
        local v34 = false
        local v35 = nil
        local v36 = nil
        local v37 = nil
        for _, v39 in pairs(v4:GetChildren()) do
            if v39.ClassName == "LinearVelocity" then
                v39.Enabled = false
            end
        end
        v14.boost[1]:SetAttribute("active", true)
        v15.boostAttackStartUp:Play(0.1, nil, 1.3)
        v15.boost:Play(0.3, nil, 1.3)
        local l_v4_0 = v4
        l_v4_0.CFrame = l_v4_0.CFrame + Vector3.new(0, 3.5, 0, 0) -- Aumentado de 2 a 3.5
        v12:SetAttribute("canMove", false)
        v12:SetAttribute("canJump", false)
        if v30 ~= nil then
            v30.Visible = true
            v23 = v30:GetPropertyChangedSignal("Visible"):Connect(function() --[[ Line: 153 ]]
                -- upvalues: v30 (copy)
                if v30.Visible == false then
                    v30.Visible = true
                end
            end)
        end
        l_LinearVelocity_0.Name = "boost"
        l_LinearVelocity_0.Attachment0 = v4:FindFirstChildOfClass("Attachment")
        l_LinearVelocity_0.ForceLimitMode = Enum.ForceLimitMode.PerAxis
        l_LinearVelocity_0.MaxAxesForce = Vector3.new(20000, 20000, 20000, 0)
        l_LinearVelocity_0.Parent = v4
        
        -- Aumentamos el componente Y (v31) de 25 a 50 para compensar gravedad en móvil
        local mobileYBoost = 50 
        l_LinearVelocity_0.VectorVelocity = l_LookVector_0 * 90 + Vector3.new(0, mobileYBoost, 0)
        
        v35 = v5.RenderStepped:Connect(function() --[[ Line: 177 ]]
            -- upvalues: v34 (ref), v19 (ref), v31 (ref), l_LinearVelocity_0 (copy), l_LookVector_0 (copy)
            if v34 == false and v19 == false then
                v34 = true
                -- Ajuste de la caída gradual de la velocidad vertical
                if v31 > 15 then
                    v31 = v31 - 0.5 -- Reducir la velocidad de caída (antes era -1)
                end
                l_LinearVelocity_0.VectorVelocity = l_LookVector_0 * 90 + Vector3.new(0, v31, 0)
                task.wait(0.03)
                v34 = false
            end
        end)
        task.delay(0.25, function() --[[ Line: 201 ]]
            -- upvalues: v20 (ref), v3 (ref), l_LinearVelocity_0 (copy), v37 (ref), v12 (ref), l_bind_0 (ref), v10 (ref), v9 (ref), v22 (ref), v29 (ref), v8 (ref)
            v20 = true
            if v3.FloorMaterial ~= Enum.Material.Air then
                l_LinearVelocity_0:Destroy()
            end
            if l_LinearVelocity_0 ~= nil and v37 ~= nil then
                if v12:GetAttribute("currentActiveDevice") ~= "mobile" then
                    l_bind_0.Visible = true
                    if v12:GetAttribute("currentActiveDevice") == "computer" then
                        l_bind_0.bind.Image = "rbxassetid://" .. v10.requestAsset("bindIcons", "space")
                    elseif v12:GetAttribute("currentActiveDevice") == "xbox" then
                        l_bind_0.bind.Image = "rbxassetid://" .. v10.requestAsset("bindIcons", "ButtonA")
                    elseif v12:GetAttribute("currentActiveDevice") == "playstation" then
                        l_bind_0.bind.Image = "rbxassetid://" .. v10.requestAsset("bindIcons", "ButtonCross")
                    end
                else
                    local v41 = v9.getJumpButton()
                    if v41 ~= nil then
                        v41.Visible = true
                        v41.icon.ImageColor3 = Color3.fromRGB(0, 255, 0)
                        v22 = v41.MouseButton1Click:Connect(function() --[[ Line: 254 ]]
                            -- upvalues: v29 (ref)
                            v29("forceLand", Enum.UserInputState.Begin)
                        end)
                    end
                end
                v8:BindActionAtPriority("forceLand", v29, false, 2002, Enum.KeyCode.Space, Enum.KeyCode.ButtonA)
            end
        end)
        v36 = l_LinearVelocity_0.Destroying:Connect(function() --[[ Line: 267 ]]
            -- upvalues: v20 (ref), v15 (ref), v14 (ref), v16 (ref), v9 (ref), v19 (ref), v12 (ref), v8 (ref), l_bind_0 (ref), v35 (ref), v23 (ref), v22 (ref), v36 (ref), v37 (ref)
            v20 = false
            v15.boost:Stop(0.2)
            v14.boost[1]:SetAttribute("active", false)
            v16:FireServer("cancelBoost")
            local v42 = v9.getJumpButton()
            if v42 ~= nil then
                v42.icon.ImageColor3 = Color3.fromRGB(255, 255, 255)
            end
            v15.boostLanding:Stop(0.1)
            if v19 == false then
                v12:SetAttribute("canMove", true)
                v12:SetAttribute("canJump", true)
            else
                task.delay(0.5, function() --[[ Line: 305 ]]
                    -- upvalues: v14 (ref), v12 (ref)
                    if v14.homingAttack[1]:GetAttribute("active") == false then
                        v12:SetAttribute("canMove", true)
                    end
                    v12:SetAttribute("canJump", true)
                end)
            end
            v8:UnbindAction("forceLand")
            l_bind_0.Visible = false
            v19 = false
            if v35 ~= nil then
                v35:Disconnect()
                v35 = nil
            end
            if v23 ~= nil then
                v23:Disconnect()
                v23 = nil
            end
            if v22 ~= nil then
                v22:Disconnect()
                v22 = nil
            end
            v36:Disconnect()
            v36 = nil
            v37:Disconnect()
            v37 = nil
        end)
        v37 = v3:GetPropertyChangedSignal("FloorMaterial"):Connect(function() --[[ Line: 363 ]]
            -- upvalues: v3 (ref), v20 (ref), l_LinearVelocity_0 (copy), v19 (ref), v18 (ref), v1 (ref), v16 (ref), v15 (ref), v6 (ref), v4 (ref)
            if v3.FloorMaterial ~= Enum.Material.Air and v20 == true then
                l_LinearVelocity_0:Destroy()
                if v19 == true then
                    require(v18.shortcuts).setForcedLandingParticles(v1)
                    v16:FireServer("boostState", "landed")
                    v15.boostLanded:Play(0.1)
                    task.delay(0.4, function() --[[ Line: 386 ]]
                        -- upvalues: v15 (ref)
                        v15.boostLanded:Stop(0.3)
                    end)
                    local v43 = {}
                    for _, v45 in pairs(v6:GetTagged("exe")) do
                        if v45:FindFirstChild("HumanoidRootPart") then
                            local v46 = RaycastParams.new()
                            v46.FilterType = Enum.RaycastFilterType.Exclude
                            v46.FilterDescendantsInstances = {
                                v45, 
                                v6:GetTagged("morphed")
                            }
                            local l_HumanoidRootPart_0 = v45.HumanoidRootPart
                            local v48 = workspace:Raycast(l_HumanoidRootPart_0.Position, Vector3.new(-0, -5, -0, -0), v46)
                            if (v4.Position - l_HumanoidRootPart_0.Position).Magnitude <= 25 then
                                if v48 ~= nil then
                                    table.insert(v43, v45)
                                end
                            end
                        end
                    end
                    v16:FireServer("boostPush", v43)
                    table.clear(v43)
                end
            end
        end)
        task.delay(1, function() --[[ Line: 445 ]]
            -- upvalues: v19 (ref), l_LinearVelocity_0 (copy)
            if v19 == false then
                l_LinearVelocity_0:Destroy()
                return
            else
                return
            end
        end)
    end
    v0.cancelBoost = function() --[[ Line: 461 ]] --[[ Name: cancelBoost ]]

    end
    v21 = v3.Died:Connect(function() --[[ Line: 466 ]]
        -- upvalues: v8 (copy)
        v8:UnbindAction("forceLand")
    end)
end
return v0