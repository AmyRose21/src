-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local v0 = {}
v0.setPunch = function(v1, v2, v3, v4, v5, v6, v7, v8) --[[ Line: 3 ]] --[[ Name: setPunch ]]
    -- upvalues: v0 (copy)
    local v9 = {}
    v7.linkSwingToAnimation(v5.punch, v2.swing)
    v7.setAnimationBoost(v5.punch)
    v0.punch = function(v10) --[[ Line: 14 ]] --[[ Name: punch ]]
        -- upvalues: v6 (copy), v7 (copy), v3 (copy), v0 (ref)
        if v10 == Enum.UserInputState.Begin and v6.block[1]:GetAttribute("active") == false and v7.checkForCooldowns(v3, "knucklesPunchCooldown") == false then
            v0.callPunch()
            v7.secureLocalCooldowns(v3, "knucklesPunchCooldown")
        end
    end
    v0.callPunch = function() --[[ Line: 33 ]] --[[ Name: callPunch ]]
        -- upvalues: v4 (copy), v6 (copy), v5 (copy), v7 (copy), v1 (copy), v9 (copy), v8 (copy)
        v4:FireServer("punch")
        v6.punch[1]:SetAttribute("active", true)
        local v11 = nil
        v11 = v5.punch.Stopped:Connect(function() --[[ Line: 45 ]]
            -- upvalues: v5 (ref), v4 (ref), v6 (ref), v7 (ref), v11 (ref)
            if not v5.punch.IsPlaying then
                v4:FireServer("cancelPunch")
                v6.punch[1]:SetAttribute("active", false)
                v7.disconnectStuff({
                    v11
                })
                v5.punch:Stop(0.2)
            end
        end)
        v7.syncHitboxes(v5.punch, {
            v1.hitbox
        }, v9, v8, false, 1.3)
        table.clear(v9)
    end
    v0.cancelPunch = function() --[[ Line: 71 ]] --[[ Name: cancelPunch ]]
        -- upvalues: v5 (copy)
        v5.punch:Stop(0.2)
    end
end
return v0