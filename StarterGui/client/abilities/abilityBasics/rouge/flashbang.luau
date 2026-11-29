-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local v0 = {}
v0.setFlashbang = function(_, v2, _, v4, v5, v6, v7, v8, v9) --[[ Line: 3 ]] --[[ Name: setFlashbang ]]
    -- upvalues: v0 (copy)
    v0.flashbang = function(v10) --[[ Line: 6 ]] --[[ Name: flashbang ]]
        -- upvalues: v8 (copy), v4 (copy), v9 (copy), v2 (copy), v7 (copy), v5 (copy)
        if v10 == Enum.UserInputState.Begin and v8.checkForCooldowns(v4, "rougeFlashbangCooldown") == false then
            local v11 = v8.requestRaycastParams(v9)
            local v12 = workspace:Raycast(v2.Position, v2.CFrame.LookVector * 5 - Vector3.new(0, 40, 0, 0), v11)
            if v12 ~= nil then
                v8.secureLocalCooldowns(v4, "rougeFlashbangCooldown")
                v7.flashbang:Play(0.1)
                v5:FireServer("flashbang", v12.Position)
            end
        end
    end
    v0.cancelFlashbang = function() --[[ Line: 34 ]] --[[ Name: cancelFlashbang ]]

    end
    local v13 = nil
    v13 = v5.OnClientEvent:Connect(function(v14) --[[ Line: 41 ]]
		-- upvalues: v6 (copy)
        if v14 == "activateFlashbang" then
            v6.flashbang[1]:SetAttribute("active", true)
            return
        else
            if v14 == "deactivateFlashbang" then
                v6.flashbang[1]:SetAttribute("active", false)
            end
            return
        end
    end)
end
return v0