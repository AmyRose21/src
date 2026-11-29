-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local v0 = {}
v0.setArmCannon = function(v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, _, v19, v20, v21, v22, _, v24, v25, v26, _) --[[ Line: 3 ]] --[[ Name: setArmCannon ]]
    -- upvalues: v0 (copy)
	local hasFired = false 
    local l_cannonMain_0 = v17:WaitForChild("armCannon"):WaitForChild("cannonMain")
    local l_Icon_0 = v3.Icon
    local v30 = v2.createMobileButton("cancelCannon", "tailsArmCannon", "button3", false, nil, true)
    local v31 = v2.createMobileButton("switchCannon", "tailsCannonSwitch", "button4", false, nil, true)
    local l_v11_Attribute_0 = v11:GetAttribute("currentActiveDevice")
    local l_actionText_0 = v19:WaitForChild("actionText")
    local l_hintText_0 = v19:WaitForChild("hintText")
    local v35 = nil
    local v36 = nil
    local v37 = nil
    local v38 = nil
    local v39 = nil
    local v40 = nil
    v30.button.message.Text = "CANCEL"
    v31.button.message.Text = "SWITCH"
    v35 = v11:GetAttributeChangedSignal("currentActiveDevice"):Connect(function() --[[ Line: 48 ]]
        -- upvalues: l_v11_Attribute_0 (ref), v11 (copy)
        l_v11_Attribute_0 = v11:GetAttribute("currentActiveDevice")
    end)
    v0.armCannon = function(v41) --[[ Line: 54 ]] --[[ Name: armCannon ]]
        -- upvalues: v21 (copy), v13 (copy), v16 (copy), v0 (ref)
        if v41 == Enum.UserInputState.Begin then
            -- [FIX ANTI-SPAM] Si la habilidad ya está activa (cargando o disparando), no hacer nada.
            if v15.armCannon[1]:GetAttribute("active") == true then return end
            
            if v21.checkForCooldowns(v13, "tailsArmCannonCooldown") == false and not v16.repair.IsPlaying then
                v0.callArmCannon()
                v21.secureLocalCooldowns(v13, "tailsArmCannonCooldown")
            end
        end
    end
    v0.callArmCannon = function() --[[ Line: 73 ]] --[[ Name: callArmCannon ]]
        -- upvalues: l_v11_Attribute_0 (ref), l_actionText_0 (copy), v26 (copy), v14 (copy), v15 (copy), v11 (copy), v8 (copy), v0 (ref), v37 (ref), v30 (copy), v38 (ref), v31 (copy), v19 (copy), v25 (copy), l_hintText_0 (copy), v16 (copy)
		hasFired = false
        if l_v11_Attribute_0 == "computer" then
            l_actionText_0.Visible = true
            l_actionText_0.Text = "CANCEL"
            l_actionText_0.bind.Image = "rbxassetid://" .. v26.requestAsset("bindIcons", "Q")
        elseif l_v11_Attribute_0 == "xbox" or l_v11_Attribute_0 == "playstation" then
            if l_v11_Attribute_0 == "xbox" then
                l_actionText_0.bind.Image = "rbxassetid://" .. v26.requestAsset("bindIcons", "ButtonB")
            elseif l_v11_Attribute_0 == "playstation" then
                l_actionText_0.bind.Image = "rbxassetid://" .. v26.requestAsset("bindIcons", "ButtonCircle")
            end
        end
        v14:FireServer("armCannon")
        v15.armCannon[1]:SetAttribute("active", true)
        v11:SetAttribute("canJump", true)
        v8:BindActionAtPriority("cancelArmCannon", v0.cancelArmCannonBind, false, 2002, Enum.KeyCode.Q, Enum.KeyCode.ButtonB)
        v37 = v30.button.MouseButton1Click:Connect(function() --[[ Line: 112 ]]
            -- upvalues: v0 (ref)
            v0.cancelArmCannonBind("cancelArmCannon", Enum.UserInputState.Begin)
        end)
        v38 = v31.button.MouseButton1Click:Connect(function() --[[ Line: 118 ]]
            -- upvalues: v19 (ref), v25 (ref), l_hintText_0 (ref)
            if v19.Parent:FindFirstChild("crosshair") == nil then
                v25.createCrosshair("cannonCrosshair")
                l_hintText_0.Text = "TAP TO SHOOT (AT CROSSHAIR)"
                return
            else
                v25.destroyAllCrosshairs()
                l_hintText_0.Text = "TAP TO SHOOT"
                return
            end
        end)
        if l_v11_Attribute_0 == "mobile" then
            v30.Visible = true
            v31.Visible = true
        end
        v16.cannonCharge:Play(0.1, nil, 1.4)
    end
    v0.cancelArmCannonBind = function(v42, v43) --[[ Line: 148 ]] --[[ Name: cancelArmCannonBind ]]
        -- upvalues: v8 (copy), v0 (ref)
        if v42 == "cancelArmCannon" and v43 == Enum.UserInputState.Begin then
            v8:UnbindAction("cancelArmCannon")
            v0.cancelArmCannon()
        end
    end
    v0.cancelArmCannon = function() --[[ Line: 161 ]] --[[ Name: cancelArmCannon ]]
        -- upvalues: l_v11_Attribute_0 (ref), v15 (copy), v26 (copy), v8 (copy), v14 (copy), v11 (copy), v16 (copy), l_actionText_0 (copy), l_hintText_0 (copy), v25 (copy), v20 (copy), v21 (copy), v37 (ref), v38 (ref), v36 (ref), v30 (copy), v31 (copy), v3 (copy), l_Icon_0 (copy)
        
        hasFired = false -- [FIX] Resetear estado para permitir próximos apuntados
        
        if l_v11_Attribute_0 == "computer" then
            v15.armCannon[1].bind.Image = "rbxassetid://" .. v26.requestAsset("bindIcons", "F")
        elseif l_v11_Attribute_0 == "xbox" then
            v15.armCannon[1].bind.Image = "rbxassetid://" .. v26.requestAsset("bindIcons", "ButtonRT")
        elseif l_v11_Attribute_0 == "playstation" then
            v15.armCannon[1].bind.Image = "rbxassetid://" .. v26.requestAsset("bindIcons", "ButtonR2")
        end

        v8:UnbindAction("shoot")
        v8:UnbindAction("cancelArmCannon")
        v14:FireServer("cancelArmCannon")
        v11:SetAttribute("canRun", true)
        v11:SetAttribute("canJump", true)
        v16.cannonIdle:Stop(0.1)
        v16.cannonCharge:Stop(0.1)
        v16.cannonAim:Stop(0.2)
        l_actionText_0.Visible = false
        l_hintText_0.Visible = false
        v25.destroyAllCrosshairs()
        v15.armCannon[1]:SetAttribute("active", false)
        v20.deactivateLookAtMouse()
        v20.deactivateShiftLock()
        v21.disconnectStuff({
            v37, 
            v38, 
            v36
        })
        v30.Visible = false
        v31.Visible = false
        v15.armCannon[1].abilityText.Text = ""
        v3.Icon = l_Icon_0
    end
    
    local function v68(v44, v45, v46) --[[ Line: 231 ]] --[[ Name: shootCannon ]]
        -- upvalues: v1 (copy), v5 (copy), v36 (ref), v8 (copy), v21 (copy), v24 (copy), l_v11_Attribute_0 (ref), v3 (copy), v22 (copy), v4 (copy), v14 (copy), v6 (copy), v10 (copy), v16 (copy), l_cannonMain_0 (copy), v19 (copy), v9 (copy)
		
        if v44 == "shoot" and v45 == Enum.UserInputState.Begin and v1.CameraSubject == v5 then
		
		    if hasFired then return end
            hasFired = true
		
            if v36 ~= nil then
                v36:Disconnect()
                v36 = nil
            end
            
            -- Bloquear inputs de cancelación y redisparo
            v8:UnbindAction("shoot")
            v8:UnbindAction("cancelArmCannon") 
			
			-- Detener solo la animación de CARGA, pero FORZAR la de APUNTAR
			v16.cannonCharge:Stop(0.1)
            v16.cannonAim:Play(0.1)
            v16.cannonIdle:Play(0.1)
			
            require(v22.shortcuts).setArmCannonAboutToShootParticles(v4)
            v14:FireServer("armCannonAboutToShoot")
            
            task.delay(0.2, function() --[[ Line: 271 ]]
                require(v22.shortcuts).shakeScreen(4, 3, 6)
                
                --[OM TAILS] Laser de Plasma Continuo por 4 segundos
                local activeDuration = 4
                local startTime = tick()
                local lastHitTimes = {}
                
                local beamPart = Instance.new("Part")
                beamPart.Name = "ContinuousBeam"
                beamPart.Color = Color3.fromRGB(255, 255, 150)
                beamPart.Material = Enum.Material.Neon
                beamPart.Anchored = true
                beamPart.CanCollide = false
                beamPart.CanTouch = false
                beamPart.CanQuery = false
                beamPart.Parent = workspace
                
                local light = Instance.new("PointLight")
                light.Color = Color3.fromRGB(255, 255, 150)
                light.Range = 25
                light.Brightness = 4
                light.Parent = l_cannonMain_0

                -- [NUEVO LOCAL] Luz de impacto en el suelo
                local impactLightPart = Instance.new("Part")
                impactLightPart.Name = "ImpactLight_Local"
                impactLightPart.Transparency = 1
                impactLightPart.Anchored = true
                impactLightPart.CanCollide = false
                impactLightPart.CanQuery = false
                impactLightPart.Size = Vector3.new(1,1,1)
                impactLightPart.Parent = workspace

                local impactLight = Instance.new("PointLight")
                impactLight.Color = Color3.fromRGB(255, 255, 150)
                impactLight.Range = 15
                impactLight.Brightness = 3
                impactLight.Parent = impactLightPart
                
                local fireSound = Instance.new("Sound")
                fireSound.SoundId = "rbxassetid://8421058187"
                fireSound.Volume = 2
                fireSound.Looped = false
                fireSound.Parent = l_cannonMain_0
                fireSound:Play()
                
                l_actionText_0.Visible = false
                v30.Visible = false
                v31.Visible = false
                
                v14:FireServer("cannonShoot", l_cannonMain_0.Position, nil)
                
                local lastServerSync = 0
                local renderConn
                
                renderConn = game:GetService("RunService").RenderStepped:Connect(function()
                    if tick() - startTime >= activeDuration or not v4 or not v4.Parent or v5.Health <= 0 then
                        if renderConn then renderConn:Disconnect() end
                        if beamPart then beamPart:Destroy() end
                        if light then light:Destroy() end
                        if fireSound then fireSound:Destroy() end
                        if impactLightPart then impactLightPart:Destroy() end
                        
                        v16.cannonAim:Stop(0.1)
                        v16.cannonIdle:Stop(0.1)
                        
                        if v5.Health > 0 then
                            v16.cannonShoot:Play(0.1)
                            
                            local l_LinearVelocity_0 = Instance.new("LinearVelocity")
                            l_LinearVelocity_0.Name = "cannonKnockback"
                            local att = v6:FindFirstChildOfClass("Attachment")
                            if not att then
                                att = Instance.new("Attachment")
                                att.Parent = v6
                            end
                            l_LinearVelocity_0.Attachment0 = att
                            l_LinearVelocity_0.ForceLimitMode = Enum.ForceLimitMode.PerAxis
                            l_LinearVelocity_0.MaxAxesForce = Vector3.new(20000, 0, 20000, 0)
                            l_LinearVelocity_0.VectorVelocity = -(v6.CFrame.LookVector * 15)
                            l_LinearVelocity_0.Parent = v6
                            v10:AddItem(l_LinearVelocity_0, 0.2)
                        end
                        
                        v0.cancelArmCannon() 
                        return
                    end
                    
                    local mouseRay
                    local l_Parent_0 = v19.Parent
                    if l_Parent_0:FindFirstChild("crosshair") then
                        local l_crosshair_0 = l_Parent_0.crosshair
                        local l_AbsolutePosition_0 = l_crosshair_0.AbsolutePosition
                        local v60 = l_crosshair_0.AbsoluteSize.X / 2
                        local v61 = l_crosshair_0.AbsoluteSize.Y / 2
                        mouseRay = v1:ViewportPointToRay(l_AbsolutePosition_0.X + v60, l_AbsolutePosition_0.Y + v61)
                    else
                        local m = game.Players.LocalPlayer:GetMouse()
                        mouseRay = m.UnitRay
                    end
                    
                    local v48 = v21.requestRaycastParams(v24)
                    local v51 = mouseRay.Direction * 1000
                    
                    local distToChar = (v1.CFrame.Position - v6.Position).Magnitude
                    local adjustedOrigin = mouseRay.Origin + (mouseRay.Direction * distToChar)
                    
                    local v53 = workspace:Raycast(adjustedOrigin, v51, v48)
                    local targetPos = v53 and v53.Position or (adjustedOrigin + v51)
                    local l_Magnitude_0 = (targetPos - l_cannonMain_0.Position).Magnitude
                    
                    local hitChar = nil
                    if v53 ~= nil then
                        local l_Instance_0 = v53.Instance
                        if l_Instance_0.Name == "collision" and l_Instance_0.Parent.Parent then
                            local l_Parent_1 = l_Instance_0.Parent.Parent
                            hitChar = if v9:HasTag(l_Parent_1, "exe") then l_Parent_1 else l_Parent_1
                        end
                    end
                    
                    beamPart.Size = Vector3.new(0.6, 0.6, l_Magnitude_0)
                    beamPart.CFrame = CFrame.lookAt(l_cannonMain_0.Position, targetPos) * CFrame.new(0, 0, -l_Magnitude_0 / 2)
                    
                    -- [NUEVO] Actualizar posición de la luz de impacto en tu cámara
                    if impactLightPart then
                        impactLightPart.Position = targetPos
                    end
                    
                    -- [FIX RED] Usamos el Remote "abilities" (v14) limitándolo a 15 llamadas por segundo para no laguear
                    if tick() - lastServerSync > 0.06 then
                        lastServerSync = tick()
                        v14:FireServer("syncTailsBeam", targetPos)
                    end
                    
                    if hitChar and v9:HasTag(hitChar, "exe") then
                        -- Enviar confirmación de Hit al servidor de forma throttled (1 vez cada 0.25s) para el knockback
                        if not lastHitTimes[hitChar] or tick() - lastHitTimes[hitChar] > 0.25 then
                            lastHitTimes[hitChar] = tick()
                            v14:FireServer("cannonShoot", targetPos, hitChar)
                            
                            local sparks = Instance.new("ParticleEmitter")
                            sparks.Texture = "rbxassetid://243098098"
                            sparks.Color = ColorSequence.new(Color3.fromRGB(255, 255, 150))
                            sparks.Size = NumberSequence.new(0.5, 0)
                            sparks.Speed = NumberRange.new(20, 40)
                            sparks.Lifetime = NumberRange.new(0.1, 0.2)
                            sparks.Parent = hitChar.PrimaryPart or hitChar:FindFirstChildWhichIsA("BasePart")
                            sparks:Emit(5)
                            game:GetService("Debris"):AddItem(sparks, 0.2)
                        end
                    end
                    
                    require(v22.shortcuts).shakeScreen(1, 1, 2)
                end)
            end)
        end
    end
    
    v39 = v12.ChildAdded:Connect(function(v69) --[[ Line: 405 ]]
        -- upvalues: l_v11_Attribute_0 (ref), v15 (copy), v26 (copy), v11 (copy), v16 (copy), l_hintText_0 (copy), v19 (copy), v20 (copy), v3 (copy), v36 (ref), v68 (copy), v8 (copy), v7 (copy), v21 (copy)
        if v69.Name == "canShoot" then
            if l_v11_Attribute_0 == "computer" then
                v15.armCannon[1].bind.Image = "rbxassetid://" .. v26.requestAsset("bindIcons", "click")
            end
            v11:SetAttribute("canRun", false)
            v16.cannonCharge:Stop(0.1)
            v16.cannonAim:Play(0.2)
            v16.cannonIdle:Play(0.1)
            if l_v11_Attribute_0 == "mobile" then
                l_hintText_0.Visible = true
                if v19.Parent:FindFirstChild("crosshair") == nil then
                    l_hintText_0.Text = "TAP TO SHOOT"
                else
                    l_hintText_0.Text = "TAP TO SHOOT (AT CROSSHAIR)"
                end
            end
            v15.armCannon[1]:SetAttribute("active", true)
            if l_v11_Attribute_0 == "mobile" then
                v20.activateShiftLock()
            elseif l_v11_Attribute_0 == "xbox" or l_v11_Attribute_0 == "playstation" then
                v20.activateShiftLock()
            elseif l_v11_Attribute_0 == "computer" then
                v20.activateLookAtMouse()
            end
            v3.Icon = "rbxassetid://" .. 11684121219
            if l_v11_Attribute_0 == "computer" then
                v36 = v3.Button1Down:Connect(function() --[[ Line: 470 ]]
                    -- upvalues: v68 (ref)
                    v68("shoot", Enum.UserInputState.Begin)
                end)
                return
            elseif l_v11_Attribute_0 == "xbox" or l_v11_Attribute_0 == "playstation" then
                v8:BindActionAtPriority("shoot", v68, false, 2002, Enum.KeyCode.ButtonR2)
                return
            elseif l_v11_Attribute_0 == "mobile" then
                v36 = v7.TouchTapInWorld:Connect(function(v70, v71) --[[ Line: 486 ]]
                    -- upvalues: v21 (ref), v68 (ref)
                    if v21.verifyTap(v70, v71) ~= nil then
                        v68("shoot", Enum.UserInputState.Begin, v70)
                    end
                end)
            end
        end
    end)
    v40 = v12.ChildAdded:Connect(function(v72) --[[ Line: 503 ]]
        -- upvalues: v15 (copy), v0 (ref), v21 (copy), v37 (ref), v38 (ref), v36 (ref)
        if v72.Name == "cannonTimer" then
            local v73 = nil
            local v74 = nil
            v73 = v72:GetPropertyChangedSignal("Value"):Connect(function() --[[ Line: 513 ]]
                -- upvalues: v15 (ref), v72 (copy)
                v15.armCannon[1].abilityText.Text = v72.Value
            end)
            do
                local l_v73_0, l_v74_0 = v73, v74
                l_v74_0 = v72.Destroying:Connect(function() --[[ Line: 520 ]]
                    -- upvalues: v0 (ref), v21 (ref), l_v74_0 (ref), l_v73_0 (ref), v37 (ref), v38 (ref), v36 (ref)
                    
                    -- [FIX] Si estamos disparando el rayo, NO cancelar el apuntado, solo limpiar el texto.
                    -- Al terminar los 4 segundos del rayo, la habilidad se cancelará por sí misma.
                    if not hasFired then
                        v0.cancelArmCannon()
                    else
                        v15.armCannon[1].abilityText.Text = ""
                    end
                    
                    v21.disconnectStuff({
                        l_v74_0, 
                        l_v73_0, 
                        v37, 
                        v38, 
                        v36
                    })
                end)
            end
        end
    end)
    v5.Died:Connect(function() --[[ Line: 532 ]]
        -- upvalues: v8 (copy)
        v8:UnbindAction("shoot")
        v8:UnbindAction("cancelArmCannon")
    end)
end
return v0