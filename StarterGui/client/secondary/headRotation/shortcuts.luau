-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local v0 = {}
v0.setShortcuts = function() --[[ Line: 3 ]] --[[ Name: setShortcuts ]]
    -- upvalues: v0 (copy)
    v0.playLookAnimation = function(v1, v2) --[[ Line: 6 ]] --[[ Name: playLookAnimation ]]
        if v1 ~= nil and not v1.IsPlaying then
            v1:Play(0.2, nil, 0.5)
        end
        for _, v4 in pairs(v2) do
            v4:Stop(0.2)
        end
    end
end
return v0