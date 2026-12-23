-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local v0 = {}
v0.setSwitchShields = function(v1, v2) --[[ Line: 3 ]] --[[ Name: setSwitchShields ]]
    -- upvalues: v0 (copy)
    local v3 = "shield"
    local v4 = require(v2.detectors.abilityDetector)
    v0.switchShields = function(v5) --[[ Line: 11 ]] --[[ Name: switchShields ]]
        -- upvalues: v0 (ref)
        if v5 == Enum.UserInputState.Begin then
            v0.callSwitchShields()
        end
    end
    v0.callSwitchShields = function() --[[ Line: 20 ]] --[[ Name: callSwitchShields ]]
        -- upvalues: v3 (ref), v1 (copy), v4 (copy)
        if v3 == "shield" then
            v3 = "waterShield"
        elseif v3 == "waterShield" then
            v3 = "fireShield"
        elseif v3 == "fireShield" then
            v3 = "shield"
        end
        v1.switchShields[1].abilityText.Text = v3
        v4.updateCurrentShieldType(v3)
    end
    v1.switchShields[1].abilityText.Text = v3
    v0.cancelSwitchShields = function() --[[ Line: 49 ]] --[[ Name: cancelSwitchShields ]]

    end
    v0.requestShieldType = function() --[[ Line: 54 ]] --[[ Name: requestShieldType ]]
        -- upvalues: v3 (ref)
        return v3
    end
end
return v0