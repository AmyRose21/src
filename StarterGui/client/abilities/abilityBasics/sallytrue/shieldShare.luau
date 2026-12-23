-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local v0 = {}
v0.setShieldShare = function(v1, v2, v3, v4, _, v6, v7, v8) --[[ Line: 3 ]] --[[ Name: setShieldShare ]]
    -- upvalues: v0 (copy)
    local v9 = nil
    local v10 = nil
    local v11 = nil
    v0.shieldShare = function(v12) --[[ Line: 13 ]] --[[ Name: shieldShare ]]
        -- upvalues: v7 (copy), v6 (copy), v0 (ref)
        if v12 == Enum.UserInputState.Begin and v7.checkForCooldowns(v6, "sallyShieldShareCooldown") == false then
            v0.callShieldShare()
        end
    end
    v0.callShieldShare = function() --[[ Line: 23 ]] --[[ Name: callShieldShare ]]
        -- upvalues: v8 (copy), v3 (copy), v7 (copy), v6 (copy)
        local v13 = require(script.Parent.shield.shieldShareLoop).requestClosestTarget()
		local _ = v8.requestShieldType()
		if v13 ~= nil then
			v3.callShield(v13)

			-- CAMBIO: Solo activar enfriamiento si NO es sallytrue
			if not v1:HasTag("sallytrue") then
				v7.secureLocalCooldowns(v6, "sallyShieldShareCooldown")
			end
		end
	end
    v0.cancelShieldShare = function() --[[ Line: 42 ]] --[[ Name: cancelShieldShare ]]

    end
    local function v15() --[[ Line: 47 ]] --[[ Name: checkForSoloState ]]
        -- upvalues: v2 (copy), v1 (copy), v4 (copy)
        if v2:HasTag(v1, "alive") then
			if #v2:GetTagged("alive") == 1 and #v2:GetTagged("downed") <= 0 then
                v4.shieldShare[1].disabled.Visible = true
                v4.shieldShare[2].disabled.Visible = true
                v4.shieldShare[1]:SetAttribute("enabled", false)
                return
            else
                v4.shieldShare[1].disabled.Visible = false
                v4.shieldShare[2].disabled.Visible = false
                v4.shieldShare[1]:SetAttribute("enabled", true)
            end
        end
    end
    v9 = v2:GetInstanceAddedSignal("alive"):Connect(v15)
    v10 = v2:GetInstanceRemovedSignal("alive"):Connect(v15)
    v11 = v2:GetInstanceRemovedSignal("downed"):Connect(v15)
    v15()
end
return v0