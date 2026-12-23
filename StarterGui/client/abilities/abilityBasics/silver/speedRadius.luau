-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local v0 = {}
v0.setSpeedRadius = function(v1, v2, v3, v4, v5, v6, v7) --[[ Line: 3 ]] --[[ Name: setSpeedRadius ]]
    -- upvalues: v0 (copy)
    local v8 = nil
    v0.speedRadius = function(v9) --[[ Line: 9 ]] --[[ Name: speedRadius ]]
        -- upvalues: v7 (copy), v2 (copy), v0 (ref)
        if v9 == Enum.UserInputState.Begin and v7.checkForCooldowns(v2, "silverSpeedRadiusCooldown") == false then
            v0.callSpeedRadius()
            v7.secureLocalCooldowns(v2, "silverSpeedRadiusCooldown")
        end
    end
    v0.callSpeedRadius = function() --[[ Line: 23 ]] --[[ Name: callSpeedRadius ]]
        -- upvalues: v5 (copy), v4 (copy), v6 (copy)
        v5.speedRadius[1]:SetAttribute("active", true)
        v4.speedRadius:Play(0.1, nil, 1.2)
        v6:FireServer("speedRadius")
    end
    v0.cancelSpeedRadius = function() --[[ Line: 36 ]] --[[ Name: cancelSpeedRadius ]]
        -- upvalues: v5 (copy), v6 (copy)
        v5.speedRadius[1]:SetAttribute("active", false)
        v6:FireServer("cancelSpeedRadius")
    end
    v8 = v3:GetInstanceRemovedSignal("speedRadius"):Connect(function(v10) --[[ Line: 46 ]]
        -- upvalues: v1 (copy), v0 (ref)
        if v10 == v1 then
            v0.cancelSpeedRadius()
        end
    end)
end
return v0