-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local v0 = {}
v0.setIndicator = function(v1, _, v3, v4, v5, _, v7, v8, _, v10, v11, _) --[[ Line: 3 ]] --[[ Name: setIndicator ]]
    -- upvalues: v0 (copy)
    local v13 = nil
    v0.indicator = function(v14) --[[ Line: 9 ]] --[[ Name: indicator ]]
        -- upvalues: v7 (copy), v8 (copy), v5 (copy)
        if v14 == Enum.UserInputState.Begin and v7.checkForCooldowns(v8, "tailsdollIndicatorCooldown") == false then
            v7.secureLocalCooldowns(v8, "tailsdollIndicatorCooldown")
            v5:FireServer("indicator")
        end
    end
    v0.cancelIndicator = function() --[[ Line: 22 ]] --[[ Name: cancelIndicator ]]

    end
    v13 = v3:GetInstanceAddedSignal("canIndicate"):Connect(function(v15) --[[ Line: 27 ]]
        -- upvalues: v1 (copy), v3 (copy), v4 (copy), v10 (copy), v11 (copy)
        if v15 == v1 and v3:HasTag(v1, "canIndicate") then
            v1.highlight.OutlineColor = Color3.fromRGB(200, 0, 0)
            v1.highlight.OutlineTransparency = 0
            v4.indicator[1]:SetAttribute("active", true)
            v10.rageWhispers:Play()
            v11.muffled.Enabled = true
            local v16 = nil
            do
                local l_v16_0 = v16
                l_v16_0 = v3:GetInstanceRemovedSignal("canIndicate"):Connect(function(v18) --[[ Line: 52 ]]
                    -- upvalues: v1 (ref), l_v16_0 (ref), v10 (ref), v11 (ref), v4 (ref)
                    if v18 == v1 then
                        l_v16_0:Disconnect()
                        l_v16_0 = nil
                        v1.highlight.OutlineTransparency = 0.999
                        v10.rageWhispers:Stop()
                        v11.muffled.Enabled = false
                        v4.indicator[1]:SetAttribute("active", false)
                    end
                end)
            end
        end
    end)
end
return v0