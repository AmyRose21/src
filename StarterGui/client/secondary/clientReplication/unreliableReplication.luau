-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

return {
    setUnreliableClientReplication = function(v0, v1, _, v3) --[[ Line: 3 ]] --[[ Name: setUnreliableClientReplication ]]
        local v4 = nil
        v4 = v1.OnClientEvent:Connect(function(v5, v6, v7) --[[ Line: 9 ]]
            -- upvalues: v0 (copy), v3 (copy)
            if v5 == "waterSplash" and v6 ~= nil and v7 ~= nil and v6 ~= v0 then
                v3.replicateWaterSplashEffect(v7)
                return
            elseif v5 == "waterRipple" and v6 ~= nil and v6 ~= v0 then
                v3.replicateWaterRippleEffect(v6)
                return
            elseif v5 == "syncTailsBeam" and v6 ~= nil and v6 ~= v0 then
                v3.syncTailsBeam(v6, v7)
                return
            else
                if v5 == "moveWater" and v6 ~= nil and v6 ~= v0 then
                    v3.replicateMoveWaterEffect(v6)
                end
                return
            end
        end)
    end
}