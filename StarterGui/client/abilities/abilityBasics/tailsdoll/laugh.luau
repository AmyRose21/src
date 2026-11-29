-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local v0 = {}
v0.setLaugh = function(v1, v2, v3, v4, v5, v6, v7) --[[ Line: 3 ]] --[[ Name: setLaugh ]]
    -- upvalues: v0 (copy)
    v0.laugh = function(v8) --[[ Line: 6 ]] --[[ Name: laugh ]]
        -- upvalues: v7 (copy), v3 (copy), v0 (ref), v4 (copy)
        if v8 == Enum.UserInputState.Begin and v7.checkForCooldowns(v3, "tailsdollLaughCooldown") == false then
            v0.callLaugh()
            v7.secureLocalCooldowns(v3, "tailsdollLaughCooldown")
            v4:FireServer("laugh")
        end
    end
    v0.callLaugh = function() --[[ Line: 21 ]] --[[ Name: callLaugh ]]
        -- upvalues: v5 (copy), v6 (copy)
        v5.laugh[1]:SetAttribute("active", true)
        v6.laugh:Play(0.2, nil, 1.15)
    end
    v0.cancelLaugh = function() --[[ Line: 31 ]] --[[ Name: cancelLaugh ]]
        -- upvalues: v5 (copy), v6 (copy), v4 (copy)
        v5.laugh[1]:SetAttribute("active", false)
        v6.laugh:Stop(0.2)
        v4:FireServer("cancelLaugh")
    end
    local v9 = nil
    v9 = v2:GetInstanceAddedSignal("laugh"):Connect(function(v10) --[[ Line: 47 ]]
        -- upvalues: v1 (copy), v2 (copy), v0 (ref), v7 (copy)
        if v10 == v1 then
            local v11 = nil
            do
                local l_v11_0 = v11
                l_v11_0 = v2:GetInstanceRemovedSignal("laugh"):Connect(function(v13) --[[ Line: 55 ]]
                    -- upvalues: v1 (ref), v0 (ref), v7 (ref), l_v11_0 (ref)
                    if v13 == v1 then
                        v0.cancelLaugh()
                        v7.disconnectStuff({
                            l_v11_0
                        })
                    end
                end)
            end
        end
    end)
end
return v0