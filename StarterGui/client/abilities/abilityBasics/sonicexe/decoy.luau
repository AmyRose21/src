local v0 = {}

function v0.setDecoy(v1, v2, v3, v4, v5, v6)
	v5.decoy[1].Visible = false
	
	local v7 = 4 - #v2:GetTagged(v1.Name .. "'s decoy")
	
    v0.decoy = function(v8)
        if v8 == Enum.UserInputState.Begin and v6.checkForCooldowns(v3, "sonicExeDecoyCooldown") == false and v5.invisibility[1]:GetAttribute("active") == true and #v2:GetTagged(v1.Name .. "'s decoy") < 4 then
            v6.secureLocalCooldowns(v3, "sonicExeDecoyCooldown")
            v4:FireServer("decoy")
        end
	end
	
	v0.cancelDecoy = function() end
	
    local v9 = nil
	local v10 = nil
	
    v9 = v2:GetInstanceAddedSignal(v1.Name .. "'s decoy"):Connect(function(_)
        v7 = 4 - #v2:GetTagged(v1.Name .. "'s decoy")
        v5.decoy[1].abilityText.Text = v7
	end)
	
    v10 = v2:GetInstanceRemovedSignal(v1.Name .. "'s decoy"):Connect(function(_)
        v7 = 4 - #v2:GetTagged(v1.Name .. "'s decoy")
        v5.decoy[1].abilityText.Text = v7
	end)
	
    v5.decoy[1].abilityText.Text = v7
end

return v0