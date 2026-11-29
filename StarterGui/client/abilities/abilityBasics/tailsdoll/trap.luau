-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local v0 = {}
v0.setTrap = function(v1, v2, v3, v4, v5, v6) --[[ Line: 3 ]] --[[ Name: setTrap ]]
    -- upvalues: v0 (copy)
    v0.trap = function(v7) --[[ Line: 6 ]] --[[ Name: trap ]]
        -- upvalues: v3 (copy), v5 (copy), v0 (ref)
        if v7 == Enum.UserInputState.Begin and v3.checkForCooldowns(v5, "tailsdollTrapCooldown") == false then
            v0.callTrap()
        end
    end
    v0.callTrap = function() --[[ Line: 16 ]] --[[ Name: callTrap ]]
        -- upvalues: v1 (copy), v4 (copy), v2 (copy), v6 (copy)
        local v8 = RaycastParams.new()
        v8.FilterType = Enum.RaycastFilterType.Exclude
        v8.FilterDescendantsInstances = {
            v1, 
            v4:GetTagged("morph")
        }
        local v9 = workspace:Raycast(v2.Position, Vector3.new(-0, -10, -0, -0), v8)
        if v9 ~= nil then
            v6:FireServer("trap", v9.Position)
            return
        else
            return
        end
    end
    v0.cancelTrap = function() --[[ Line: 41 ]] --[[ Name: cancelTrap ]]

    end
end
return v0