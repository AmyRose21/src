-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

return {
    setMorphedDetector = function(v0, _, v2) --[[ Line: 3 ]] --[[ Name: setMorphedDetector ]]
        local v3 = nil
        v3 = v2.PlayerAdded:Connect(function(v4) --[[ Line: 9 ]]
            -- upvalues: v0 (copy)
            v4.CharacterAdded:Connect(function(v5) --[[ Line: 11 ]]
                -- upvalues: v0 (ref)
                v0.createHighlight(v5)
            end)
        end)
        for _, v7 in pairs(v2:GetPlayers()) do
            if v7.Character ~= nil then
                v0.createHighlight(v7.Character)
            end
            v7.CharacterAdded:Connect(function(v8) --[[ Line: 28 ]]
                -- upvalues: v0 (copy)
                v0.createHighlight(v8)
            end)
        end
    end
}