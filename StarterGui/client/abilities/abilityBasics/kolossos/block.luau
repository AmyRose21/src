-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local v0 = {}
v0.setBlock = function(v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11) --[[ Line: 3 ]] --[[ Name: setBlock ]]
    -- upvalues: v0 (copy)
    local v12 = nil
    local v13 = nil
    local v14 = nil
    local v15 = false
    v0.block = function(v16) --[[ Line: 16 ]] --[[ Name: block ]]
        -- upvalues: v3 (copy), v6 (copy), v8 (copy), v0 (ref), v7 (copy)
        if v16 == Enum.UserInputState.Begin and v3.checkForCooldowns(v6, "kolossosBlockCooldown") == false and v8.attack[1]:GetAttribute("active") == false and v8.grab[1]:GetAttribute("active") == false and v8.charge[1]:GetAttribute("active") == false then
            v0.callBlock()
            v3.secureLocalCooldowns(v6, "kolossosBlockCooldown")
            v7:FireServer("block")
        end
    end
    v0.callBlock = function() --[[ Line: 36 ]] --[[ Name: callBlock ]]
        -- upvalues: v15 (ref), v8 (copy), v9 (copy)
        v15 = false
        v8.block[1]:SetAttribute("active", true)
        v9.block:Play(0.2)
    end
    v0.cancelBlock = function() --[[ Line: 49 ]] --[[ Name: cancelBlock ]]
        -- upvalues: v7 (copy), v8 (copy), v10 (copy), v1 (copy), v15 (ref), v9 (copy)
        v7:FireServer("cancelBlock")
        v8.block[1]:SetAttribute("active", false)
        if v10:HasTag(v1, "iframes") and v15 == false then
            v15 = true
            v9.block:Stop(0.05)
            v9.blockUsed:Play(0.05)
            return
        else
            v9.block:Stop(0.2)
            return
        end
    end
    v12 = v10:GetInstanceRemovedSignal("blocking"):Connect(function(v17) --[[ Line: 77 ]]
        -- upvalues: v1 (copy), v0 (ref)
        if v17 == v1 then
            v0.cancelBlock()
        end
    end)
    v13 = v6.ChildAdded:Connect(function(v18) --[[ Line: 87 ]]
        -- upvalues: v0 (ref)
        if v18.Name == "kolossosBlockCooldown" then
            local v19 = nil
            local v20 = nil
            do
                local l_v19_0, l_v20_0 = v19, v20
                l_v19_0 = v18:GetPropertyChangedSignal("Value"):Connect(function() --[[ Line: 98 ]]
                    -- upvalues: l_v19_0 (ref), l_v20_0 (ref), v0 (ref)
                    l_v19_0:Disconnect()
                    l_v19_0 = nil
                    l_v20_0:Disconnect()
                    l_v20_0 = nil
                    v0.cancelBlock()
                end)
                l_v20_0 = v18.Destroying:Connect(function() --[[ Line: 115 ]]
                    -- upvalues: l_v19_0 (ref), l_v20_0 (ref), v0 (ref)
                    l_v19_0:Disconnect()
                    l_v19_0 = nil
                    l_v20_0:Disconnect()
                    l_v20_0 = nil
                    v0.cancelBlock()
                end)
            end
        end
    end)
    v14 = v5.ChildAdded:Connect(function(v23) --[[ Line: 134 ]]
        -- upvalues: v9 (copy), v4 (copy), v7 (copy), v2 (copy), v11 (copy)
        if v23.Name == "grappling" then
            local v24 = nil
            local v25 = nil
            v9.revertedGrapple:Play(0.1, nil, 0.8)
            v4:SetAttribute("canMove", false)
            v4:SetAttribute("canJump", false)
            v24 = v9.revertedGrapple:GetMarkerReachedSignal("pushing"):Connect(function() --[[ Line: 153 ]]
                -- upvalues: v7 (ref), v2 (ref), v11 (ref)
                v7:FireServer("revertGrapple")
                local l_LinearVelocity_0 = Instance.new("LinearVelocity")
                l_LinearVelocity_0.Name = "pushKnockback"
                l_LinearVelocity_0.Attachment0 = v2:FindFirstChildOfClass("Attachment")
                l_LinearVelocity_0.ForceLimitMode = Enum.ForceLimitMode.PerAxis
                l_LinearVelocity_0.MaxAxesForce = Vector3.new(20000, 0, 20000, 0)
                l_LinearVelocity_0.VectorVelocity = -v2.CFrame.LookVector * 15
                l_LinearVelocity_0.Parent = v2
                v11:AddItem(l_LinearVelocity_0, 0.2)
            end)
            do
                local l_v24_0, l_v25_0 = v24, v25
                l_v25_0 = v9.revertedGrapple.Stopped:Connect(function() --[[ Line: 179 ]]
                    -- upvalues: l_v25_0 (ref), l_v24_0 (ref), v4 (ref)
                    l_v25_0:Disconnect()
                    l_v25_0 = nil
                    l_v24_0:Disconnect()
                    l_v24_0 = nil
                    v4:SetAttribute("canMove", true)
                    v4:SetAttribute("canJump", true)
                end)
            end
        end
    end)
end
return v0