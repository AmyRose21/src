-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local v0 = {}
v0.setHeatWave = function(v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20) --[[ Line: 3 ]] --[[ Name: setHeatWave ]]
    -- upvalues: v0 (copy)
    local _ = v1:WaitForChild("arrowBeam")
    local v22 = {}
    local v23 = nil
    local v24 = nil
    local v25 = nil
    local v26 = nil
    local l_bind_0 = v19:WaitForChild("bind")
    local l_hintText_0 = v19:WaitForChild("hintText")
    v0.heatWave = function(v29) --[[ Line: 28 ]] --[[ Name: heatWave ]]
        -- upvalues: v8 (copy), v10 (copy), v12 (copy), v4 (copy), v0 (ref)
        if v29 == Enum.UserInputState.Begin and v8.FloorMaterial ~= Enum.Material.Air and v10.fireTornado[1]:GetAttribute("active") == false and v12.checkForCooldowns(v4, "blazeHeatWaveCooldown") == false then
            v12.secureLocalCooldowns(v4, "blazeHeatWaveCooldown")
            v0.callHeatWave()
        end
    end
    v0.callHeatWave = function() --[[ Line: 48 ]] --[[ Name: callHeatWave ]]
        -- upvalues: v10 (copy), v11 (copy), v5 (copy), v13 (copy), v23 (ref), v2 (copy), v0 (ref), l_bind_0 (copy), v20 (copy), v18 (copy), v12 (copy), v17 (copy), l_hintText_0 (copy)
        v10.heatWave[1]:SetAttribute("active", true)
        v11:FireServer("heatWave")
        if v5:GetAttribute("currentActiveDevice") == "computer" then
            v13.activateLookAtMouse()
            v23 = v2.Button1Down:Connect(function() --[[ Line: 93 ]]
                -- upvalues: v0 (ref)
                v0.releaseHeatWave("releaseHeatWave", Enum.UserInputState.Begin)
            end)
            l_bind_0.Visible = true
            l_bind_0.bind.Image = "rbxassetid://" .. v20.requestAsset("bindIcons", "click")
            return
        else
            v13.activateShiftLock()
            v23 = v18.TouchTapInWorld:Connect(function(v30, v31) --[[ Line: 109 ]]
                -- upvalues: v12 (ref), v0 (ref)
                if v12.verifyTap(v30, v31) ~= nil then
                    v0.releaseHeatWave("releaseHeatWave", Enum.UserInputState.Begin, v30)
                end
            end)
            v17:BindActionAtPriority("releaseHeatWave", v0.releaseHeatWave, false, 2002, Enum.KeyCode.ButtonX)
            if v5:GetAttribute("currentActiveDevice") == "mobile" then
                l_hintText_0.Text = "TAP THE SCREEN"
                l_hintText_0.Visible = true
                return
            else
                l_bind_0.Visible = true
                if v5:GetAttribute("currentActiveDevice") == "xbox" then
                    l_bind_0.bind.Image = "rbxassetid://" .. v20.requestAsset("bindIcons", "ButtonX")
                    return
                else
                    if v5:GetAttribute("currentActiveDevice") == "playstation" then
                        l_bind_0.bind.Image = "rbxassetid://" .. v20.requestAsset("bindIcons", "ButtonSquare")
                    end
                    return
                end
            end
        end
    end
    v0.releaseHeatWave = function(v32, v33) --[[ Line: 151 ]] --[[ Name: releaseHeatWave ]]
        -- upvalues: v13 (copy), v5 (copy), v7 (copy), v23 (ref), l_bind_0 (copy), l_hintText_0 (copy), v17 (copy), v9 (copy), v11 (copy), v14 (copy), v0 (ref)
        if v32 == "releaseHeatWave" and v33 == Enum.UserInputState.Begin then
            local v35 = nil
            local v36 = nil
            local v37 = nil
            local v38 = nil
            local v39 = nil
            if v23 ~= nil then
                v23:Disconnect()
                v23 = nil
            end
            l_bind_0.Visible = false
            l_hintText_0.Visible = false
            v17:UnbindAction("releaseHeatWave")
            v9.heatWave:Play(0.2, nil, 1.2)
            
            v13.deactivateShiftLock()
            v13.deactivateLookAtMouse()
            v5:SetAttribute("canMove", false)
            v5:SetAttribute("canJump", false)
            
            -- [FIX INMOVILIDAD] Desactivar rotación mientras hace la animación
            if v8 then v8.AutoRotate = false end
            
            v11:FireServer("heatWaveAboutToRelease")
            
            v35 = v9.heatWave:GetMarkerReachedSignal("fire"):Connect(function()
                v11:FireServer("setHeatWaveParticles")
            end)
            v36 = v9.heatWave:GetMarkerReachedSignal("swing"):Connect(function()
                v11:FireServer("setHeatWaveParticles", "swing")
            end)
            
            do
                local l_v35_0, l_v36_0, l_v37_0, l_v38_0, l_v39_0 = v35, v36, v37, v38, v39
                l_v37_0 = v9.heatWave:GetMarkerReachedSignal("release"):Connect(function()
                    -- [FIX APUNTADO PERFECTO] Capturamos la posición exactamente en el impacto
                    local targetPos = nil
                    local mouse = game.Players.LocalPlayer:GetMouse()
                    if v5:GetAttribute("currentActiveDevice") == "mobile" then
                        targetPos = v7.CFrame.Position + v7.CFrame.LookVector * 100
                    else
                        if mouse and mouse.Hit then targetPos = mouse.Hit.Position end
                    end
                    
                    local hrp = v8 and v8.Parent and v8.Parent:FindFirstChild("HumanoidRootPart")
                    if hrp and targetPos then
                        local lookDir = Vector3.new(targetPos.X - hrp.Position.X, 0, targetPos.Z - hrp.Position.Z).Unit
                        -- Clavamos a Blaze mirando fijamente hacia donde disparó
                        hrp.CFrame = CFrame.lookAt(hrp.Position, hrp.Position + lookDir)
                    end
                    
                    -- Enviamos la posición exacta al servidor
                    v11:FireServer("releaseHeatWave", targetPos)
                    require(v14.shortcuts).shakeScreen(6, 5, 10)
                    
                    -- [FIX ENDLAG] Damos 0.2s de penalización de movimiento para asegurar que no glitchee
                    task.delay(0.2, function()
                        v5:SetAttribute("canMove", true)
                        v5:SetAttribute("canJump", true)
                        if v8 then v8.AutoRotate = true end
                    end)
                end)
                
                l_v38_0 = v9.heatWave:GetMarkerReachedSignal("punch"):Connect(function()
                    v11:FireServer("setHeatWaveParticles", "punch")
                end)
                
                l_v39_0 = v9.heatWave.Stopped:Connect(function()
                    l_v39_0:Disconnect() l_v39_0 = nil
                    l_v35_0:Disconnect() l_v35_0 = nil
                    l_v36_0:Disconnect() l_v36_0 = nil
                    l_v37_0:Disconnect() l_v37_0 = nil
                    l_v38_0:Disconnect() l_v38_0 = nil
                    v0.cancelHeatWave()
                end)
            end
        end
    end
    v0.cancelHeatWave = function() --[[ Line: 281 ]] --[[ Name: cancelHeatWave ]]
        -- upvalues: v23 (ref), l_bind_0 (copy), l_hintText_0 (copy), v10 (copy), v13 (copy), v5 (copy), v17 (copy), v11 (copy)
        if v23 ~= nil then
            v23:Disconnect()
            v23 = nil
        end
        l_bind_0.Visible = false
        l_hintText_0.Visible = false
        v10.heatWave[1]:SetAttribute("active", false)
        v13.deactivateShiftLock()
        v13.deactivateLookAtMouse()
        v5:SetAttribute("canMove", true)
        v5:SetAttribute("canJump", true)
        v10.heatWave[1].abilityText.Text = ""
        v17:UnbindAction("releaseHeatWave")
        v11:FireServer("cancelHeatWave")
    end
    v24 = v15:GetInstanceAddedSignal("heatWave"):Connect(function(v46) --[[ Line: 321 ]]
        -- upvalues: v15 (copy), v6 (copy), v16 (copy), v22 (copy), v11 (copy)
        local l_hitbox_0 = v46:WaitForChild("hitbox")
        local v48 = v15:HasTag(v6, "team1") and "team1" or v15:HasTag(v6, "team2") and "team2" or nil
        local v49 = nil
        local v50 = nil
        v49 = v16.RenderStepped:Connect(function() --[[ Line: 334 ]]
            -- upvalues: l_hitbox_0 (copy), v6 (ref), v15 (ref), v48 (copy), v22 (ref), v11 (ref)
            local l_workspace_PartsInPart_0 = workspace:GetPartsInPart(l_hitbox_0)
            for _, v53 in pairs(l_workspace_PartsInPart_0) do
                if v53:IsDescendantOf(v6) == false and v53.Name == "collision" then
                    local l_Parent_0 = v53.Parent.Parent
                    local v55 = v15:HasTag(l_Parent_0, "team1") and "team1" or v15:HasTag(l_Parent_0, "team2") and "team2" or nil
                    if (v48 ~= v55 or v48 == nil or v55 == nil) and table.find(v22, l_Parent_0) == nil and v15:HasTag(l_Parent_0, "exe") and not v15:HasTag(l_Parent_0, "stunned") then
                        table.insert(v22, l_Parent_0)
                        v11:FireServer("heatWaveTarget", l_Parent_0)
                    end
                end
            end
        end)
        v50 = v15:GetInstanceRemovedSignal("heatWave"):Connect(function(v56) --[[ Line: 372 ]]
            -- upvalues: v46 (copy), v50 (ref), v49 (ref), v22 (ref)
            if v46 == v56 then
                v50:Disconnect()
                v50 = nil
                v49:Disconnect()
                v49 = nil
                table.clear(v22)
            end
        end)
    end)
    v25 = v3.ChildAdded:Connect(function(v57) --[[ Line: 393 ]]
        -- upvalues: v10 (copy), v0 (ref)
        if v57.Name == "heatWaveTimer" then
            local v58 = nil
            local v59 = nil
            v10.heatWave[1].abilityText.Text = v57.Value
            v58 = v57:GetPropertyChangedSignal("Value"):Connect(function() --[[ Line: 406 ]]
                -- upvalues: v10 (ref), v57 (copy)
                v10.heatWave[1].abilityText.Text = v57.Value
            end)
            do
                local l_v58_0, l_v59_0 = v58, v59
                l_v59_0 = v57.Destroying:Connect(function() --[[ Line: 413 ]]
                    -- upvalues: v0 (ref), l_v59_0 (ref), l_v58_0 (ref)
                    v0.cancelHeatWave()
                    l_v59_0:Disconnect()
                    l_v59_0 = nil
                    l_v58_0:Disconnect()
                    l_v58_0 = nil
                end)
            end
        end
    end)
    v26 = v8.Died:Connect(function() --[[ Line: 432 ]]
        -- upvalues: v17 (copy)
        v17:UnbindAction("releaseHeatWave")
    end)
end
return v0