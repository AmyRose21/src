-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local v0 = {}
v0.setSlash = function(v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13) --[[ Line: 3 ]] --[[ Name: setSlash ]]
    -- upvalues: v0 (copy)
    local v14 = {}
    v7.linkSwingToAnimation(v8.slash, v5.swing)
    v7.setAnimationBoost(v8.slash)
    v0.slash = function(v15) --[[ Line: 14 ]] --[[ Name: slash ]]
        -- upvalues: v7 (copy), v6 (copy), v9 (copy), v0 (ref)
        if v15 == Enum.UserInputState.Begin and v7.checkForCooldowns(v6, "tailsdollSlashCooldown") == false and v9.attack[1]:GetAttribute("active") == false then
            v0.callSlash()
            v7.secureLocalCooldowns(v6, "tailsdollSlashCooldown")
        end
    end
    v0.callSlash = function() --[[ Line: 30 ]] --[[ Name: callSlash ]]
        -- upvalues: v2 (copy), v13 (copy), v1 (copy), v8 (copy), v12 (copy), v9 (copy), v10 (copy), v7 (copy), v3 (copy), v4 (copy), v14 (copy), v11 (copy)
        local l_LinearVelocity_0 = Instance.new("LinearVelocity")
        local _ = v2:FindFirstChildOfClass("Attachment")
        local _ = Instance.new("AlignOrientation")
        local v19 = nil
        local v20 = nil
        local v21 = nil
        if v2:FindFirstChild("lungeSlowdown") then
            v2.lungeSlowdown.Enabled = false
        end
        v19 = v13.RenderStepped:Connect(function() --[[ Line: 54 ]]
            -- upvalues: v1 (ref), l_LinearVelocity_0 (copy), v2 (ref)
            if v1.MoveDirection == Vector3.new(0, 0, 0, 0) then
                l_LinearVelocity_0.VectorVelocity = v2.CFrame.LookVector * 90
                return
            else
                l_LinearVelocity_0.VectorVelocity = v1.MoveDirection * 90
                return
            end
        end)
        v20 = v8.slash:GetMarkerReachedSignal("swoosh"):Connect(function() --[[ Line: 68 ]]
            -- upvalues: l_LinearVelocity_0 (copy), v2 (ref), v12 (ref)
            l_LinearVelocity_0.Name = "slashBoost"
            l_LinearVelocity_0.Attachment0 = v2:FindFirstChildOfClass("Attachment")
            l_LinearVelocity_0.ForceLimitMode = Enum.ForceLimitMode.PerAxis
            l_LinearVelocity_0.MaxAxesForce = Vector3.new(20000, 0, 20000, 0)
            l_LinearVelocity_0.VectorVelocity = v2.CFrame.LookVector * 90
            l_LinearVelocity_0.Parent = v2
            -- [TD-V1] Dash extendido 0.3s -> 0.5s (pedido de la dueña)
            v12:AddItem(l_LinearVelocity_0, 0.5)
        end)
        v21 = v8.slash.Stopped:Connect(function() --[[ Line: 88 ]]
            -- upvalues: v21 (ref), v19 (ref), v20 (ref), v9 (ref), v10 (ref)
            v21:Disconnect()
            v21 = nil
            v19:Disconnect()
            v19 = nil
            v20:Disconnect()
            v20 = nil
            v9.slash[1]:SetAttribute("active", false)
            v10:FireServer("cancelSlash")
        end)
        v9.slash[1]:SetAttribute("active", true)
        v10:FireServer("slash")
        v7.syncHitboxes(v8.slash, {
            v3.hitbox, 
            v4.hitbox
        }, v14, v11, false, 1.2)
        table.clear(v14)
    end
    v0.cancelSlash = function() --[[ Line: 126 ]] --[[ Name: cancelSlash ]]
        -- upvalues: v8 (copy)
        v8.slash:Stop(0.15)
    end
end
return v0