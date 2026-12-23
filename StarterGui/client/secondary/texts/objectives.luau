-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

return {
    setObjectives = function(v0, v1, v2, v3, v4) --[[ Line: 3 ]] --[[ Name: setObjectives ]]
        local v5 = nil
        local function v6() --[[ Line: 9 ]]
            -- upvalues: v1 (copy), v2 (copy), v4 (copy), v3 (copy), v0 (copy)
            if not v1:HasTag(v2, "exe") then
                if v4.Value ~= "teamVsTeam" then
                    if not v1:HasTag(v2, "collapsing") then
                        if v3:FindFirstChild("you can't run") then
                            v0.Text = "SURVIVE UNTIL THE EXIT OPENS"
                            if #v1:GetTagged("exit") > 0 then
                                v0.Text = "FIND THE EXIT AND ESCAPE"
                                return
                            end
                        elseif v3:FindFirstChild("not perfect") then
                            if #v1:GetTagged("dullRing") > 0 and not v1:HasTag(v2, "collapsingImmunity") then
                                v0.Text = "LEAVE THE STAGE"
                                return
                            elseif #v1:GetTagged("exit") <= 0 and v1:HasTag(v2, "collapsingImmunity") then
                                v0.Text = "SURVIVE UNTIL THE EXIT SPAWNS"
                                return
                            elseif #v1:GetTagged("exit") > 0 and v1:HasTag(v2, "collapsingImmunity") then
                                v0.Text = "FIND THE EXIT AND ESCAPE"
                                return
                            else
                                v0.Text = "SURVIVE UNTIL YOU CAN LEAVE THE STAGE"
                                return
                            end
                        else
                            v0.Text = "SURVIVE UNTIL THE EXIT SPAWNS"
                            if #v1:GetTagged("exit") > 0 then
                                v0.Text = "FIND THE EXIT AND ESCAPE"
                                return
                            end
                        end
                    else
                        v0.Text = "LEAVE"
                        return
                    end
                elseif v4.Value == "teamVsTeam" then
                    v0.Text = "SURVIVE LONGER THAN THE OTHER TEAM"
                    return
                end
            elseif v4.Value ~= "teamVsTeam" or not v1:HasTag(v2, "minion") then
                if #v1:GetTagged("alive") == 1 and #v1:GetTagged("downed") <= 0 then
                    v0.Text = "KILL " .. string.upper(v1:GetTagged("alive")[1].Name)
                else
                    v0.Text = "KILL THE REMAINING SURVIVORS"
                end
                if #v1:GetTagged("exit") > 0 then
                    if #v1:GetTagged("alive") == 1 and #v1:GetTagged("downed") <= 0 then
                        v0.Text = "MAKE SURE " .. string.upper(v1:GetTagged("alive")[1].Name) .. " DOES NOT ESCAPE"
                        return
                    else
                        v0.Text = "MAKE SURE NOBODY ESCAPES"
                        return
                    end
                end
            elseif v4.Value == "teamVsTeam" then
                v0.Text = "KILL THE OTHER TEAM MEMBERS"
            end
        end
        v5 = v1:GetInstanceAddedSignal("morphed"):Connect(function(v7) --[[ Line: 120 ]]
            -- upvalues: v2 (copy), v6 (copy), v1 (copy)
            if v7 == v2 then
                v6()
                local v8 = nil
                local v9 = nil
                local v10 = nil
                local v11 = nil
                local v12 = nil
                local v13 = nil
                local v14 = nil
                local v15 = nil
                local v16 = nil
                local v17 = nil
                local v18 = nil
                local v19 = nil
                v8 = v1:GetInstanceAddedSignal("exit"):Connect(v6)
                v9 = v1:GetInstanceAddedSignal("dullRing"):Connect(v6)
                v10 = v1:GetInstanceAddedSignal("collapsing"):Connect(v6)
                v11 = v1:GetInstanceRemovedSignal("collapsing"):Connect(v6)
                v12 = v1:GetInstanceAddedSignal("collapsingImmunity"):Connect(function(v20) --[[ Line: 165 ]]
                    -- upvalues: v2 (ref), v6 (ref)
                    if v20 == v2 then
                        v6()
                    end
                end)
                v13 = v1:GetInstanceRemovedSignal("collapsingImmunity"):Connect(function(v21) --[[ Line: 174 ]]
                    -- upvalues: v2 (ref), v6 (ref)
                    if v21 == v2 then
                        v6()
                    end
                end)
                v14 = v1:GetInstanceAddedSignal("alive"):Connect(v6)
                v15 = v1:GetInstanceRemovedSignal("alive"):Connect(v6)
                v16 = v1:GetInstanceAddedSignal("downed"):Connect(v6)
                v17 = v1:GetInstanceRemovedSignal("downed"):Connect(v6)
                do
                    local l_v8_0, l_v9_0, l_v10_0, l_v11_0, l_v12_0, l_v13_0, l_v14_0, l_v15_0, l_v16_0, l_v17_0, l_v18_0, l_v19_0 = v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19
                    l_v19_0 = v1:GetInstanceRemovedSignal("morphed"):Connect(function(v34) --[[ Line: 195 ]]
                        -- upvalues: v2 (ref), l_v19_0 (ref), l_v8_0 (ref), l_v9_0 (ref), l_v10_0 (ref), l_v11_0 (ref), l_v12_0 (ref), l_v13_0 (ref), l_v14_0 (ref), l_v15_0 (ref), l_v16_0 (ref), l_v17_0 (ref), l_v18_0 (ref)
                        if v34 == v2 then
                            l_v19_0:Disconnect()
                            l_v19_0 = nil
                            l_v8_0:Disconnect()
                            l_v8_0 = nil
                            l_v9_0:Disconnect()
                            l_v9_0 = nil
                            l_v10_0:Disconnect()
                            l_v10_0 = nil
                            l_v11_0:Disconnect()
                            l_v11_0 = nil
                            l_v12_0:Disconnect()
                            l_v12_0 = nil
                            l_v13_0:Disconnect()
                            l_v13_0 = nil
                            l_v14_0:Disconnect()
                            l_v14_0 = nil
                            l_v15_0:Disconnect()
                            l_v15_0 = nil
                            l_v16_0:Disconnect()
                            l_v16_0 = nil
                            l_v17_0:Disconnect()
                            l_v17_0 = nil
                            l_v18_0:Disconnect()
                            l_v18_0 = nil
                        end
                    end)
                    l_v18_0 = v1:GetInstanceAddedSignal("exe"):Connect(function(v35) --[[ Line: 262 ]]
                        -- upvalues: v2 (ref), v6 (ref)
                        if v35 == v2 then
                            v6()
                        end
                    end)
                end
            end
        end)
    end
}