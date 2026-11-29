-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local v0 = {}
v0.setShortcuts = function(v1, v2, v3, v4, v5) --[[ Line: 3 ]] --[[ Name: setShortcuts ]]
    -- upvalues: v0 (copy)
    v0.resetTimer = function() --[[ Line: 6 ]] --[[ Name: resetTimer ]]
        -- upvalues: v1 (copy), v2 (copy), v5 (copy), v3 (copy), v4 (copy)
        v1.Position = v2
        v5.exitTimerTween:Cancel()
        v5.exitTimerIconTween:Cancel()
        v5.exitTimericonTweenB:Cancel()
        v5.dullRingTimerTween:Cancel()
        v5.dullRingTimerIconTween:Cancel()
        v5.dullTimericonTweenB:Cancel()
        v3.TextColor3 = Color3.fromRGB(255, 255, 255)
        v4.shadow.ImageColor3 = Color3.fromRGB(255, 255, 255)
        v4.tick.shadow.ImageColor3 = Color3.fromRGB(255, 255, 255)
    end
end
return v0