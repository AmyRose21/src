-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local v0 = {}
v0.setFireTornado = function(_, v2, v3, v4, v5, v6, _, v8, v9, v10, v11, v12, v13, v14, v15) --[[ Line: 3 ]] --[[ Name: setFireTornado ]]
    -- upvalues: v0 (copy)
    local l_fireTornadoHitbox_0 = v2.torso.fireTornadoHitbox
    local v17 = nil
    local v18 = {}
    v0.fireTornado = function(v19) --[[ Line: 17 ]] --[[ Name: fireTornado ]]
        -- upvalues: v11 (copy), v14 (copy), v5 (copy), v0 (ref)
        if v19 == Enum.UserInputState.Begin and v11.heatWave[1]:GetAttribute("active") == false and v14.checkForCooldowns(v5, "blazeFireTornadoCooldown") == false then
            v14.secureLocalCooldowns(v5, "blazeFireTornadoCooldown")
            v0.callFireTornado()
        end
    end
    v0.callFireTornado = function() --[[ Line: 36 ]] --[[ Name: callFireTornado ]]
        -- upvalues: v11 (copy), v13 (copy), v12 (copy), v6 (copy), v4 (copy), v3 (copy), v8 (copy), l_fireTornadoHitbox_0 (copy), v2 (copy), v18 (copy), v10 (copy), v15 (copy), v0 (ref), v9 (copy)
        v11.fireTornado[1]:SetAttribute("active", true)
        v13.fireTornadoCharge:Play(0.2)
        v12:FireServer("chargeFireTornado")
        v6:SetAttribute("canMove", false)
        v6:SetAttribute("canJump", false)
        v6:SetAttribute("muteFootstepSounds", true)
        task.delay(0.5, function() --[[ Line: 56 ]]
            -- upvalues: v11 (ref), v4 (ref), v6 (ref), v13 (ref), v12 (ref), v3 (ref), v8 (ref), l_fireTornadoHitbox_0 (ref), v2 (ref), v18 (ref), v10 (ref), v15 (ref), v0 (ref), v9 (ref)
            if v11.fireTornado[1]:GetAttribute("active") == true then
                local l_LinearVelocity_0 = Instance.new("LinearVelocity")
                local v21 = false
                local v22 = 125
                local l_LookVector_0 = v4.CFrame.LookVector
                local v24 = nil
                local v25 = nil
                local v26 = nil
                v6:SetAttribute("canMove", true)
                v13.fireTornado:Play(0.1, nil, 1.3)
                v13.fireTornadoCharge:Stop(0.1)
                v12:FireServer("fireTornado")
                v3.AutoRotate = false
                l_LinearVelocity_0.Name = "fireTornadoBoost"
                l_LinearVelocity_0.Attachment0 = v4:FindFirstChildOfClass("Attachment")
                l_LinearVelocity_0.ForceLimitMode = Enum.ForceLimitMode.PerAxis
                l_LinearVelocity_0.MaxAxesForce = Vector3.new(20000, 0, 20000, 0)
                l_LinearVelocity_0.VectorVelocity = v4.CFrame.LookVector * v22
                l_LinearVelocity_0.Parent = v4
                v24 = v8.RenderStepped:Connect(function() --[[ Line: 108 ]]
                    -- upvalues: l_fireTornadoHitbox_0 (ref), v2 (ref), v18 (ref), v10 (ref), v15 (ref)
                    local l_workspace_PartsInPart_0 = workspace:GetPartsInPart(l_fireTornadoHitbox_0)
                    for _, v29 in pairs(l_workspace_PartsInPart_0) do
                        if v29:IsDescendantOf(v2) == false and v29.Name == "collision" then
                            local l_Parent_0 = v29.Parent.Parent
                            local v31 = table.find(v18, l_Parent_0)
                            if l_Parent_0 ~= nil and v10:HasTag(l_Parent_0, "exe") and v31 == nil then
                                table.insert(v18, l_Parent_0)
                                v15:FireServer(l_Parent_0)
                                task.delay(0.35, function() --[[ Line: 136 ]]
                                    -- upvalues: v18 (ref), l_Parent_0 (copy)
                                    for v32, v33 in pairs(v18) do
                                        if v33 == l_Parent_0 then
                                            table.remove(v18, v32)
                                        end
                                    end
                                end)
                            end
                        end
                    end
                end)
                v25 = v8.RenderStepped:Connect(function() --[[ Line: 159 ]]
                    -- upvalues: v3 (ref), l_LinearVelocity_0 (copy), v22 (ref), l_LookVector_0 (ref), v21 (ref)
                    if v3.MoveDirection ~= Vector3.new(0, 0, 0, 0) then
                        l_LinearVelocity_0.VectorVelocity = v3.MoveDirection * v22
                        l_LookVector_0 = v3.MoveDirection
                    else
                        l_LinearVelocity_0.VectorVelocity = l_LookVector_0 * v22
                    end
                    if v21 == false then
                        v21 = true
                        v22 = v22 * 0.95
                        task.wait(0.1)
                        v21 = false
                    end
                end)
                v26 = l_LinearVelocity_0.Destroying:Connect(function() --[[ Line: 191 ]]
                    -- upvalues: v26 (ref), v24 (ref), v25 (ref), v6 (ref), v13 (ref), v0 (ref)
                    v26:Disconnect()
                    v26 = nil
                    v24:Disconnect()
                    v24 = nil
                    v25:Disconnect()
                    v25 = nil
                    v6:SetAttribute("canJump", true)
                    v13.fireTornado:Stop(0.1)
                    v0.cancelFireTornado()
                end)
                v9:AddItem(l_LinearVelocity_0, 3)
                return
            else
                v0.cancelFireTornado()
                return
            end
        end)
    end
    v0.cancelFireTornado = function() --[[ Line: 229 ]] --[[ Name: cancelFireTornado ]]
        -- upvalues: v12 (copy), v3 (copy), v13 (copy), v6 (copy), v11 (copy), v4 (copy)
        v12:FireServer("cancelFireTornado")
        v3.AutoRotate = true
        v13.fireTornado:Stop(0.2)
        v13.fireTornadoCharge:Stop(0.2)
        v6:SetAttribute("muteFootstepSounds", false)
        v11.fireTornado[1]:SetAttribute("active", false)
        if v4:FindFirstChild("fireTornadoBoost") then
            v4.fireTornadoBoost:Destroy()
        end
    end
    v17 = v10:GetInstanceRemovedSignal("spinning"):Connect(function(v34) --[[ Line: 257 ]]
        -- upvalues: v2 (copy), v0 (ref)
        if v34 == v2 then
            v0.cancelFireTornado()
        end
    end)
end
return v0