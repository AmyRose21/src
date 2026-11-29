local v0 = {}
local CollectionService = game:GetService("CollectionService")

v0.setOrb = function(v1, v2, v3, v4, v5, v6, v7, v8, _, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21)
    local v22 = v16.createMobileButton("switchOrb", "tailsCannonSwitch", "button4", false, nil, true)
    local l_v2_Attribute_0 = v2:GetAttribute("currentActiveDevice")
    local l_middle_0 = v4:WaitForChild("arm2"):WaitForChild("hand"):WaitForChild("hand2"):WaitForChild("middle")
    local l_actionText_0 = v19:WaitForChild("actionText")
    local l_hintText_0 = v19:WaitForChild("hintText")
    local v28 = false
    local v29 = nil
    local v31 = nil
    v22.button.message.Text = "SWITCH"
    
    -- [[!]] NUEVA VARIABLE DE ESTADO (DEBOUNCE) [[!]]
    local isPreparingThrow = false

    -- [[!]] FUNCIÓN CENTRALIZADA PARA ENTRAR EN MODO APUNTADO (FASE 2) [[!]]
    local function enterAimingMode()
        if isPreparingThrow then return end -- Evita doble ejecución
        isPreparingThrow = true

        -- Limpiar cualquier bind de la fase 1
        v8:UnbindAction("throwOrb") 

        -- 1. Visualmente activo
        v11.orb[1]:SetAttribute("active", true)
        
        -- 2. REACTIVAR MODO DE APUNTADO (Crosshair + ShiftLock)
        if v2:GetAttribute("currentActiveDevice") ~= "mobile" then
            l_actionText_0.Visible = true
            v14.activateLookAtMouse()
            
            -- [FIX 1] Eliminada la creación de la mira en PC/Consolas para que solo quede en Móvil.
            
            if v2:GetAttribute("currentActiveDevice") == "computer" then
                l_actionText_0.bind.Image = "rbxassetid://" .. v15.requestAsset("bindIcons", "click")
            end
            
            v11.orb[1].abilityText.Text = "CLICK TO THROW!"
        else
            v14.activateShiftLock()
            v22.button.message.Text = "THROW"
            v22.Visible = true
            v11.orb[1].abilityText.Text = "TAP SCREEN!"
        end
        
        -- 3. Lógica de Lanzamiento del EXE
        local function executeSilverThrow(action, state, input)
            if state == Enum.UserInputState.Begin then
                -- Obtener la dirección del mouse/cámara
                local ray = v6.UnitRay
                if v2:GetAttribute("currentActiveDevice") == "mobile" then
                    ray = Ray.new(v1.CFrame.Position, v1.CFrame.LookVector)
                end
                
                local rayParams = v13.requestRaycastParams(v21)
                local result = workspace:Raycast(ray.Origin, ray.Direction * 250, rayParams)
                local targetPos = result and result.Position or (ray.Origin + ray.Direction * 250)
                
                v10:FireServer("throwOrb", targetPos)
                v12.orbThrow:Play(0.2)
                
                v8:UnbindAction("ExecuteSilverThrow")
                v0.cancelOrb(true)
            end
        end
        
        -- [FIX CONTROLES] Vincular Click Izquierdo, R2 y también la tecla "E"
        v8:BindActionAtPriority("ExecuteSilverThrow", executeSilverThrow, false, 3000, Enum.UserInputType.MouseButton1, Enum.UserInputType.Touch, Enum.KeyCode.ButtonR2, Enum.KeyCode.E)
    end

    v0.orb = function(v33)
        if v33 == Enum.UserInputState.Begin then
            if v1:HasTag("SilverHolding") then 
                return 
            end

            if v13.checkForCooldowns(v18, "silverOrbCooldown") == false then
                if v11.barrier[1]:GetAttribute("active") == false then
                    v13.secureLocalCooldowns(v18, "silverOrbCooldown")
                    v0.callOrb()
                    return
                end
            elseif v11.orb[1]:GetAttribute("active") == true then
                v0.cancelOrb()
            end
        end
    end

    local function v36(v34, v35)
        if v34 == "cancelOrb" and v35 == Enum.UserInputState.Begin then
            v0.cancelOrb()
        end
    end

    v0.callOrb = function()
        v28 = false
        v10:FireServer("orb")
        require(v20.shortcuts).setOrbStartUpParticles(v4, true)
        
        if v2:GetAttribute("currentActiveDevice") ~= "mobile" then
            l_actionText_0.Visible = true
            v14.activateLookAtMouse()
            if v2:GetAttribute("currentActiveDevice") == "computer" then
                l_actionText_0.bind.Image = "rbxassetid://" .. v15.requestAsset("bindIcons", "Q")
            elseif v2:GetAttribute("currentActiveDevice") == "xbox" then
                l_actionText_0.bind.Image = "rbxassetid://" .. v15.requestAsset("bindIcons", "ButtonB")
            elseif v2:GetAttribute("currentActiveDevice") == "playstation" then
                l_actionText_0.bind.Image = "rbxassetid://" .. v15.requestAsset("bindIcons", "ButtonCircle")
            end
            v31 = v6.Button1Down:Connect(function()
                v0.throwOrb("throwOrb", Enum.UserInputState.Begin)
            end)
        else
            v22.Visible = true
            l_hintText_0.Visible = true
            if v19.Parent:FindFirstChild("crosshair") == nil then
                l_hintText_0.Text = "TAP TO THROW"
            else
                l_hintText_0.Text = "TAP TO THROW (AT CROSSHAIR)"
            end
            v14.activateShiftLock()
            v29 = v22.button.MouseButton1Click:Connect(function()
                if v19.Parent:FindFirstChild("crosshair") == nil then
                    v17.createCrosshair("orbCrosshair")
                    l_hintText_0.Text = "TAP TO THROW (AT CROSSHAIR)"
                    return
                else
                    v17.destroyAllCrosshairs()
                    l_hintText_0.Text = "TAP TO THROW"
                    return
                end
            end)
            v31 = v7.TouchTapInWorld:Connect(function(v37, v38)
                if v13.verifyTap(v37, v38) ~= nil then
                    v0.throwOrb("throwOrb", Enum.UserInputState.Begin, v37)
                end
            end)
        end
        v12.holdingOrb:Play(0.2)
        v11.orb[1]:SetAttribute("active", true)
        v8:BindActionAtPriority("throwOrb", v0.throwOrb, false, 2002, Enum.KeyCode.ButtonR2)
        v8:BindActionAtPriority("cancelOrb", v36, false, 2002, Enum.KeyCode.Q, Enum.KeyCode.ButtonB)
    end

    v0.throwOrb = function(v39, v40, v41)
        if v39 == "throwOrb" and v40 == Enum.UserInputState.Begin then
            local v42 = nil
            local v43 = v13.requestRaycastParams(v21)
            v42 = if v41 ~= nil and l_v2_Attribute_0 == "mobile" then workspace.CurrentCamera:ViewportPointToRay(v41.X, v41.Y) else v6.UnitRay
            local v44 = v42.Direction * 200
            local v45 = Ray.new(v42.Origin, v44)
            local v46 = workspace:Raycast(v42.Origin, v44, v43)
            
            if v46 ~= nil then
                v10:FireServer("throwOrb", v46.Position)
            else
                v10:FireServer("throwOrb", v45.Direction * 200)
            end
            v12.orbThrow:Play(0.2)
            v28 = true
            v0.cancelOrb(true)
        end
    end

    v0.cancelOrb = function(isFired)
        l_middle_0.charge.Enabled = false
        v17.destroyAllCrosshairs()
        v22.Visible = false
        l_hintText_0.Visible = false
        l_actionText_0.Visible = false
        v8:UnbindAction("throwOrb")
        v8:UnbindAction("cancelOrb")
        v8:UnbindAction("ExecuteSilverThrow")
        
        if not isFired then
            v10:FireServer("cancelOrb")
        end
        
        v14.deactivateLookAtMouse()
        v14.deactivateShiftLock()
		v12.holdingOrb:Stop(0.2)
        v11.orb[1]:SetAttribute("active", false)
        if v31 ~= nil then v31:Disconnect() v31 = nil end
        if v29 ~= nil then v29:Disconnect() v29 = nil end

        isPreparingThrow = false
        
        -- [FIX 2 y 3] Forzar la limpieza del texto siempre al cancelar/soltar
        if v11.orb[1] then
            v11.orb[1].abilityText.Text = ""
        end
    end

    -- [[!]] NUEVO LISTENER DE EVENTO REMOTO DIRECTO [[!]]
    local replicationConnection = v10.OnClientEvent:Connect(function(eventName)
        if eventName == "silverGrabSuccess" then
            enterAimingMode()
        end
    end)
    
    -- Se mantiene como un fallback por si el evento fallara, pero el evento es más rápido.
    CollectionService:GetInstanceAddedSignal("SilverHolding"):Connect(function(char)
        if char == v1 then
            enterAimingMode()
        end
    end)

    CollectionService:GetInstanceRemovedSignal("SilverHolding"):Connect(function(char)
        if char == v1 then
            v0.cancelOrb(false)
        end
    end)

    v30 = v3.ChildAdded:Connect(function(v55)
        if v55.Name == "orbTimer" and v55.Parent ~= nil then
            local v56, v57
            v11.orb[1].abilityText.Text = v55.Value
            v11.orb[2].button.message.Text = "CANCEL (" .. v55.Value .. ")"
            v56 = v55:GetPropertyChangedSignal("Value"):Connect(function()
                v11.orb[1].abilityText.Text = v55.Value
                v11.orb[2].button.message.Text = "CANCEL (" .. v55.Value .. ")"
            end)
            l_v57_0 = v55.Destroying:Connect(function()
                if l_v57_0 then l_v57_0:Disconnect() l_v57_0 = nil end
                if v56 then v56:Disconnect() v56 = nil end
                if not v28 then v0.cancelOrb() end
                v11.orb[1].abilityText.Text = ""
                v11.orb[2].button.message.Text = ""
            end)
        end
    end)
    v32 = v5.Died:Connect(function()
        v8:UnbindAction("throwOrb")
        v8:UnbindAction("cancelOrb")
        v8:UnbindAction("ExecuteSilverThrow")
        if replicationConnection then replicationConnection:Disconnect() end
    end)
end
return v0