-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local v0 = {}
v0.setScreenEffects = function(v1, v2, v3, v4, v5, v6, v7, v8, v9, v10) --[[ Line: 3 ]] --[[ Name: setScreenEffects ]]
    -- upvalues: v0 (copy)
    local v11 = TweenInfo.new(1, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, 0, false, 0)
    local v12 = TweenInfo.new(0.5, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, 0, false, 0)
    local v13 = TweenInfo.new(1, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
    local v14 = TweenInfo.new(0.5, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
    v0.createHurtEffect = function(v15, v16) --[[ Line: 15 ]] --[[ Name: createHurtEffect ]]
        -- upvalues: v3 (copy), v2 (copy), v6 (copy), v4 (copy)
        if v3.Value == false then
            local l_ImageLabel_0 = Instance.new("ImageLabel")
            l_ImageLabel_0.Image = "rbxassetid://22606915"
            l_ImageLabel_0.Name = "hurt"
            l_ImageLabel_0.ImageColor3 = v15
            l_ImageLabel_0.Size = UDim2.new(1, 0, 1, 0)
            l_ImageLabel_0.BackgroundTransparency = 1
            l_ImageLabel_0.ImageTransparency = 0.5
            l_ImageLabel_0.Parent = v2
            l_ImageLabel_0.ZIndex = -1
            local v18 = TweenInfo.new(v16 or 0.5, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
            v6:Create(l_ImageLabel_0, v18, {
                ImageTransparency = 1
            }):Play()
            v4:AddItem(l_ImageLabel_0, v16 * 2)
        end
    end
    v0.shakeController = function(v19, v20) --[[ Line: 53 ]] --[[ Name: shakeController ]]
        -- upvalues: v10 (copy), v8 (copy), v3 (copy), v9 (copy)
        if v10.controllerVibration.Value == true and v8.GamepadEnabled and v3.Value == false then
            v9:SetMotor(Enum.UserInputType.Gamepad1, Enum.VibrationMotor.Large, v20 or 0.8)
            task.delay(v19 or 0.3, function() --[[ Line: 68 ]]
                -- upvalues: v9 (ref)
                v9:SetMotor(Enum.UserInputType.Gamepad1, Enum.VibrationMotor.Large, 0)
            end)
        end
    end
    v0.shakeScreen = function(v21, v22, v23) --[[ Line: 77 ]] --[[ Name: shakeScreen ]]
        -- upvalues: v10 (copy), v3 (copy), v1 (copy), v7 (copy)
        local l_screenShake_0 = v10.screenShake
        if l_screenShake_0 ~= nil and l_screenShake_0.Value == true and v3.Value == false then
            local _ = v1.FieldOfView
            local v26 = nil
            local v27 = false
            local v28 = 0
            do
                local l_v26_0, l_v27_0, l_v28_0 = v26, v27, v28
                l_v26_0 = v7.RenderStepped:Connect(function() --[[ Line: 98 ]]
                    -- upvalues: l_v27_0 (ref), l_v28_0 (ref), v21 (copy), v1 (ref), v22 (copy), v23 (copy), l_v26_0 (ref)
                    if l_v27_0 == false then
                        l_v27_0 = true
                        if l_v28_0 < v21 then
                            v1.CFrame = v1.CFrame * CFrame.Angles(math.random(-v22, v23) / 360, math.random(-v22, v23) / 360, math.random(-3, 3) / 360)
                            l_v28_0 = l_v28_0 + 1
                        else
                            l_v26_0:Disconnect()
                            l_v26_0 = nil
                        end
                        task.wait(0.05)
                        l_v27_0 = false
                    end
                end)
            end
        end
    end
    v0.createImage = function(v32, v33, v34, v35, v36) --[[ Line: 130 ]] --[[ Name: createImage ]]
        -- upvalues: v2 (copy), v3 (copy), v6 (copy), v12 (copy)
        if v2:FindFirstChild(v32) == nil and v3.Value == false then
            local l_ImageLabel_1 = Instance.new("ImageLabel")
            l_ImageLabel_1.Size = UDim2.new(1, 0, 1, 0)
            l_ImageLabel_1.Name = v32
            l_ImageLabel_1.BackgroundTransparency = 1
            l_ImageLabel_1.ImageTransparency = 1
            l_ImageLabel_1.Image = v33
            l_ImageLabel_1.ImageColor3 = v34
            l_ImageLabel_1.ZIndex = -1
            l_ImageLabel_1.Parent = v2
            if v36 == true then
                v6:Create(l_ImageLabel_1, v12, {
                    ImageTransparency = v35
                }):Play()
                return
            else
                l_ImageLabel_1.ImageTransparency = 0
            end
        end
    end
    v0.animateImageViaSound = function(v38, v39, v40) --[[ Line: 169 ]] --[[ Name: animateImageViaSound ]]
        -- upvalues: v2 (copy), v7 (copy)
        if v2:FindFirstChild(v39) then
            local v41 = v2[v39]
            local v42 = nil
            local v43 = nil
            v42 = v7.Stepped:Connect(function() --[[ Line: 186 ]]
                -- upvalues: v41 (copy), v40 (copy), v38 (copy)
                v41.ImageTransparency = v40 - v38.PlaybackLoudness / 1700
            end)
            do
                local l_v42_0, l_v43_0 = v42, v43
                l_v43_0 = v41.Destroying:Connect(function() --[[ Line: 193 ]]
                    -- upvalues: l_v43_0 (ref), l_v42_0 (ref)
                    l_v43_0:Disconnect()
                    l_v43_0 = nil
                    if l_v42_0 ~= nil then
                        l_v42_0:Disconnect()
                        l_v42_0 = nil
                    end
                end)
            end
        end
    end
    v0.removeImage = function(v46, v47, v48) --[[ Line: 215 ]] --[[ Name: removeImage ]]
        -- upvalues: v2 (copy), v6 (copy), v12 (copy), v13 (copy)
        if v2:FindFirstChild(v46) then
            if v47 == true then
                local v49 = v6:Create(v2[v46], v12, {
                    ImageTransparency = 1
                })
                if v48 == true then
                    v49 = v6:Create(v2[v46], v13, {
                        ImageTransparency = 1
                    })
                end
                v49:Play()
                task.delay(3, function() --[[ Line: 236 ]]
                    -- upvalues: v2 (ref), v46 (copy)
                    if v2:FindFirstChild(v46) then
                        v2[v46]:Destroy()
                    end
                end)
                return
            else
                v2[v46]:Destroy()
            end
        end
    end
    v0.setFovTween = function(v50) --[[ Line: 253 ]] --[[ Name: setFovTween ]]
        -- upvalues: v3 (copy), v6 (copy), v1 (copy)
        if v3.Value == false then
            local v51 = TweenInfo.new(0.1, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, true, 0)
            v6:Create(v1, v51, {
                FieldOfView = v50
            }):Play()
        end
    end
    v0.createChaseStatic = function() --[[ Line: 269 ]] --[[ Name: createChaseStatic ]]
        -- upvalues: v3 (copy), v8 (copy), v0 (ref)
        if v3.Value == false and not v8.TouchEnabled then
            v0.createStatic("chaseStatic", Color3.fromRGB(255, 255, 255), 0.2, "rbxassetid://783048619")
        end
    end
	
	v0.playGodsTrickery = function()
		-- Verificar que el jugador no esté muerto/viendo Game Over
		if v3.Value == false then
			local blackFrame = Instance.new("Frame")
			blackFrame.Size = UDim2.new(1, 0, 1, 0)
			blackFrame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
			blackFrame.BackgroundTransparency = 1
			blackFrame.ZIndex = 100 -- Por encima de todo
			blackFrame.Parent = v2 -- El HUD

			-- Sonido del Truco de Dios Global
			local sfx = Instance.new("Sound")
			sfx.SoundId = "rbxassetid://88631266198268" -- [SONIDO ACTUALIZADO]
			sfx.Volume = 3
			sfx.Parent = workspace
			sfx:Play()
			v4:AddItem(sfx, 3)

			-- Sacudida de cámara masiva
			v0.shakeScreen(8, 15, 25)

			-- Parpadeo aleatorio rápido
			local flickerConn = v7.RenderStepped:Connect(function()
				blackFrame.BackgroundTransparency = math.random() > 0.5 and 0.1 or 1
			end)

			-- Eliminar el efecto cuando el EXE se teletransporta (1.8s)
			task.delay(1.8, function()
				if flickerConn then flickerConn:Disconnect() end
				blackFrame:Destroy()
			end)
		end
	end
	
    v0.removeStatic = function(v52) --[[ Line: 284 ]] --[[ Name: removeStatic ]]
        -- upvalues: v2 (copy), v6 (copy), v4 (copy)
        if v2:FindFirstChild(v52) then
            local v53 = TweenInfo.new(1, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
            v6:Create(v2[v52], v53, {
                ImageTransparency = 1
            }):Play()
            v4:AddItem(v2[v52], 1)
        end
    end
    v0.createStatic = function(v54, v55, v56, v57, v58, v59) --[[ Line: 303 ]] --[[ Name: createStatic ]]
        -- upvalues: v3 (copy), v2 (copy)
        if v3.Value == false then
            if v2:FindFirstChild(v54) then
                v2[v54]:Destroy()
            end
            local l_ImageLabel_2 = Instance.new("ImageLabel")
            l_ImageLabel_2.Name = v54 or "static"
            l_ImageLabel_2.Size = UDim2.new(1, 0, 1, 0)
            l_ImageLabel_2.BackgroundTransparency = 1
            l_ImageLabel_2.ZIndex = v58 or -2
            l_ImageLabel_2.Image = v57 or "rbxassetid://236543215"
            l_ImageLabel_2.ImageTransparency = v56
            l_ImageLabel_2.ImageColor3 = v55
            l_ImageLabel_2.Parent = v59 or v2
        end
    end
    v0.setTransition = function(v61, v62) --[[ Line: 336 ]] --[[ Name: setTransition ]]
        -- upvalues: v2 (copy), v6 (copy), v14 (copy), v4 (copy)
        local l_Frame_0 = Instance.new("Frame")
        l_Frame_0.BackgroundTransparency = 0
        l_Frame_0.Size = UDim2.new(1, 0, 1, 0)
        l_Frame_0.BackgroundColor3 = v62
        l_Frame_0.Parent = v2
        local v64 = v6:Create(l_Frame_0, v14, {
            BackgroundTransparency = 1
        })
        task.delay(v61, function() --[[ Line: 353 ]]
            -- upvalues: v64 (copy)
            v64:Play()
        end)
        v4:AddItem(l_Frame_0, 5)
    end
    v0.setScreenBloodStain = function(v65) --[[ Line: 363 ]] --[[ Name: setScreenBloodStain ]]
        -- upvalues: v3 (copy), v0 (ref), v5 (copy), v2 (copy), v6 (copy), v11 (copy), v4 (copy)
        if v3.Value == false then
            local v66 = v0.requestTable("bloodStainRotations")
            local v67 = v0.requestTable("bloodStainPositions")
            local v68 = v0.requestTable("bloodStains")[math.random(1, 2)]
            local l_ImageLabel_3 = Instance.new("ImageLabel")
            l_ImageLabel_3.Name = "bloodStain"
            l_ImageLabel_3.BackgroundTransparency = 1
            l_ImageLabel_3.ImageColor3 = v68[2]
            l_ImageLabel_3.Image = v68[1]
            l_ImageLabel_3.ScaleType = "Fit"
            l_ImageLabel_3.Size = UDim2.new(0.34, 0, 0.6, 0)
            l_ImageLabel_3.ZIndex = -1
            if v65 ~= nil and v5:HasTag(v65, "metalsonic") then
                l_ImageLabel_3.ImageColor3 = Color3.fromRGB(0, 0, 0)
            end
            l_ImageLabel_3.Rotation = v66[math.random(1, #v66)]
            local v70 = math.random(1, #v67)
            local v71 = math.random(-25, 25) / 100
            local v72 = math.random(-3, 3) / 100
            l_ImageLabel_3.Position = v67[v70] + UDim2.new(v71, 0, v72, 0)
            l_ImageLabel_3.Parent = v2
            local v73 = TweenInfo.new(0.1, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, 0, false, 0)
            v6:Create(l_ImageLabel_3, v73, {
                Size = UDim2.new(0.37400000000000005, 0, 0.66, 0)
            }):Play()
            local v74 = v6:Create(l_ImageLabel_3, v11, {
                ImageTransparency = 1
            })
            task.delay(2, function() --[[ Line: 434 ]]
                -- upvalues: v74 (copy), v4 (ref), l_ImageLabel_3 (copy)
                v74:Play()
                v4:AddItem(l_ImageLabel_3, 1)
            end)
        end
    end
    v0.setStaticAnimator = function() --[[ Line: 446 ]] --[[ Name: setStaticAnimator ]]
        -- upvalues: v2 (copy), v0 (ref), v7 (copy)
        local v75 = nil
        v75 = v2.ChildAdded:Connect(function(v76) --[[ Line: 452 ]]
            -- upvalues: v0 (ref), v7 (ref)
            if v76.ClassName == "ImageLabel" then
                local v77 = nil
                local v78 = 0
                local v79 = false
                local v80 = nil
                if v76.Image == "rbxassetid://236543215" then
                    v80 = v0.requestTable("hallucinationFrames")
                elseif v76.Image == "rbxassetid://783048619" then
                    v80 = v0.requestTable("chaseStaticFrames")
                end
                do
                    local l_v77_0, l_v78_0, l_v79_0, l_v80_0 = v77, v78, v79, v80
                    l_v77_0 = v7.Stepped:Connect(function() --[[ Line: 477 ]]
                        -- upvalues: l_v79_0 (ref), l_v80_0 (ref), v76 (copy), l_v77_0 (ref), l_v78_0 (ref)
                        if l_v79_0 == false and l_v80_0 ~= nil then
                            l_v79_0 = true
                            if v76.Parent == nil then
                                l_v77_0:Disconnect()
                            end
                            if l_v78_0 + 1 < #l_v80_0 then
                                l_v78_0 = l_v78_0 + 1
                            else
                                l_v78_0 = 1
                            end
                            v76.Image = l_v80_0[l_v78_0][1]
                            v76.Rotation = l_v80_0[l_v78_0][2]
                            task.wait(0.03)
                            l_v79_0 = false
                        end
                    end)
                end
            end
        end)
    end
    v0.requestTable = function(v85) --[[ Line: 513 ]] --[[ Name: requestTable ]]
        local v86 = {
            hallucinationFrames = {
                {
                    "rbxassetid://236543215", 
                    0
                }, 
                {
                    "rbxassetid://236543215", 
                    180
                }, 
                {
                    "rbxassetid://236777652", 
                    0
                }, 
                {
                    "rbxassetid://236777652", 
                    180
                }
            }, 
            chaseStaticFrames = {
                {
                    "rbxassetid://783048619", 
                    0
                }, 
                {
                    "rbxassetid://783049597", 
                    0
                }, 
                {
                    "rbxassetid://783050550", 
                    0
                }, 
                {
                    "rbxassetid://783051596", 
                    0
                }, 
                {
                    "rbxassetid://783052683", 
                    0
                }
            }, 
            bloodStains = {
                {
                    "rbxassetid://1930719778", 
                    Color3.fromRGB(170, 0, 0)
                }, 
                {
                    "rbxassetid://1930718603", 
                    Color3.fromRGB(170, 0, 0)
                }, 
                {
                    "rbxassetid://9685348010", 
                    Color3.fromRGB(255, 0, 0)
                }
            }, 
            bloodStainPositions = {
                UDim2.new(0.463, 0, 0.65, 0), 
                UDim2.new(0.463, 0, -0.2, 0)
            }, 
            bloodStainRotations = {
                90, 
                180, 
                270, 
                45, 
                120, 
                220
            }
        }
        if v86[v85] ~= nil then
            return v86[v85]
        else
            return
        end
    end
end
return v0