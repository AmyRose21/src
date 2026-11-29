-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

return {
    setSoloState = function(v0, v1, v2) --[[ Line: 4 ]] --[[ Name: setSoloState ]]
        local v3 = nil
        local v4 = nil
        local v5 = nil
        local v6 = nil
        local function v10() --[[ Line: 16 ]]
            -- upvalues: v1 (copy), v2 (copy), v0 (copy)
            if #v1:GetTagged("alive") == 1 and #v1:GetTagged("downed") <= 0 and #v1:GetTagged("exe") >= 3 then
                local v7 = false
                for _, v9 in pairs(v2:GetChildren()) do
                    if v7 == false and v9:FindFirstChild("escaped") then
                        v7 = true
                    end
                end
                if v7 == false then
                    v0:SetAttribute("solo", true)
                end
            end
        end
        v3 = v1:GetInstanceRemovedSignal("in-game"):Connect(function() --[[ Line: 52 ]]
            -- upvalues: v1 (copy), v0 (copy)
            if #v1:GetTagged("in-game") <= 0 then
                v0:SetAttribute("solo", false)
            end
        end)
        v4 = v1:GetInstanceRemovedSignal("alive"):Connect(function() --[[ Line: 63 ]]
            -- upvalues: v10 (copy)
            v10()
        end)
        v5 = v1:GetInstanceRemovedSignal("downed"):Connect(function() --[[ Line: 69 ]]
            -- upvalues: v10 (copy)
            v10()
        end)
        v6 = v1:GetInstanceAddedSignal("exe"):Connect(function() --[[ Line: 75 ]]
            -- upvalues: v10 (copy)
            v10()
        end)
    end
}