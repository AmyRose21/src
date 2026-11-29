-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local v0 = {}
v0.setBlock = function(v1, v2, v3, v4, v5, v6, v7, v8) --[[ Line: 3 ]] --[[ Name: setBlock ]]
    -- upvalues: v0 (copy)
    local v9 = nil
    local v10 = nil
    local v11 = nil
    v0.block = function(v12) --[[ Line: 13 ]] --[[ Name: block ]]
        -- upvalues: v6 (copy), v8 (copy), v4 (copy), v0 (ref)
        if v12 == Enum.UserInputState.Begin and v6.punch[1]:GetAttribute("active") == false and v8.checkForCooldowns(v4, "knucklesBlockCooldown") == false then
            v8.secureLocalCooldowns(v4, "knucklesBlockCooldown")
            v0.callBlock()
        end
    end
    v0.callBlock = function() --[[ Line: 32 ]] --[[ Name: callBlock ]]
        -- upvalues: v5 (copy), v6 (copy), v7 (copy)
        v5:FireServer("block")
        v6.block[1]:SetAttribute("active", true)
        v7.block:Play(0.1)
    end
    v0.cancelBlock = function() --[[ Line: 45 ]] --[[ Name: cancelBlock ]]
        -- upvalues: v6 (copy), v7 (copy), v3 (copy), v1 (copy), v5 (copy)
        v6.block[1]:SetAttribute("active", false)
        v7.block:Stop(0.2)
        if v3:HasTag(v1, "blocking") then
            v5:FireServer("cancelBlock")
        end
    end
    v9 = v7.block:GetMarkerReachedSignal("hit"):Connect(function() --[[ Line: 62 ]]
        -- upvalues: v2 (copy)
        v2.blocking:Play()
    end)
    v10 = v3:GetInstanceRemovedSignal("blocking"):Connect(function(v13) --[[ Line: 69 ]]
        -- upvalues: v1 (copy), v0 (ref)
        if v13 == v1 then
            v0.cancelBlock()
        end
    end)
    v11 = v4.ChildAdded:Connect(function(v14) --[[ Line: 79 ]]
        -- upvalues: v0 (ref)
        if v14.Name == "knucklesBlockCooldown" then
            local v15 = nil
            local v16 = nil
            do
                local l_v15_0, l_v16_0 = v15, v16
                l_v15_0 = v14:GetPropertyChangedSignal("Value"):Connect(function() --[[ Line: 90 ]]
                    -- upvalues: l_v15_0 (ref), l_v16_0 (ref), v0 (ref)
                    l_v15_0:Disconnect()
                    l_v15_0 = nil
                    l_v16_0:Disconnect()
                    l_v16_0 = nil
                    v0.cancelBlock()
                end)
                l_v16_0 = v14.Destroying:Connect(function() --[[ Line: 107 ]]
                    -- upvalues: l_v15_0 (ref), l_v16_0 (ref), v0 (ref)
                    l_v15_0:Disconnect()
                    l_v15_0 = nil
                    l_v16_0:Disconnect()
                    l_v16_0 = nil
                    v0.cancelBlock()
                end)
            end
        end
    end)
end
return v0