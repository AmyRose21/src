-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local v0 = {}
v0.setIndicator = function(v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, _) --[[ Line: 3 ]] --[[ Name: setIndicator ]]
    -- upvalues: v0 (copy)
    local v15 = TweenInfo.new(0.5, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
    local v16 = nil
    local v17 = nil
    local v18 = nil
    v0.indicator = function(v19) --[[ Line: 17 ]] --[[ Name: indicator ]]
        -- upvalues: v8 (copy), v10 (copy), v6 (copy)
        if v19 == Enum.UserInputState.Begin and v8.checkForCooldowns(v10, "kolossosIndicatorCooldown") == false then
            v8.secureLocalCooldowns(v10, "kolossosIndicatorCooldown")
            v6:FireServer("indicator")
        end
    end
    v0.cancelIndicator = function() --[[ Line: 30 ]] --[[ Name: cancelIndicator ]]

    end
    v18 = v4:GetInstanceAddedSignal("canIndicate"):Connect(function(v20) --[[ Line: 35 ]]
        -- upvalues: v1 (copy), v4 (copy), v5 (copy), v16 (ref), v3 (copy), v2 (copy), v15 (copy), v12 (copy), v7 (copy), v13 (copy), v17 (ref), v9 (copy), v11 (copy)
        if v20 == v1 and v4:HasTag(v1, "canIndicate") then
            v1.highlight.OutlineColor = Color3.fromRGB(200, 0, 0)
            v1.highlight.OutlineTransparency = 0
            v5.indicator[1]:SetAttribute("active", true)
            v16 = v3:Create(v2.colorCorrection, v15, {
                TintColor = Color3.fromRGB(255, 70, 70)
            })
            v16:Play()
            v12.rageWhispers:Play()
            v7.createImage("rageBorder", "rbxassetid://15629026059", Color3.fromRGB(0, 0, 0), 0, true)
            v13.muffled.Enabled = true
            v17 = v2.colorCorrection:GetPropertyChangedSignal("TintColor"):Connect(function() --[[ Line: 65 ]]
                -- upvalues: v16 (ref), v2 (ref)
                if v16.PlaybackState == Enum.PlaybackState.Completed then
                    v2.colorCorrection.TintColor = Color3.fromRGB(255, 70, 70)
                end
            end)
            local v21 = nil
            do
                local l_v21_0 = v21
                l_v21_0 = v4:GetInstanceRemovedSignal("canIndicate"):Connect(function(v23) --[[ Line: 79 ]]
                    -- upvalues: v1 (ref), l_v21_0 (ref), v17 (ref), v7 (ref), v16 (ref), v12 (ref), v13 (ref), v9 (ref), v11 (ref), v2 (ref), v3 (ref), v15 (ref), v5 (ref)
                    if v23 == v1 then
                        l_v21_0:Disconnect()
                        l_v21_0 = nil
                        if v17 ~= nil then
                            v17:Disconnect()
                            v17 = nil
                        end
                        v7.removeImage("rageBorder", true)
                        v1.highlight.OutlineTransparency = 0.999
                        if v16 ~= nil then
                            v16:Cancel()
                        end
                        v12.rageWhispers:Stop()
                        v13.muffled.Enabled = false
                        local v24 = v9.findCurrentMap()
                        if v11:GetAttribute("isBeingChased") == true then
                            v9.requestEnviroment(v24, "bypass", true)
                        else
                            v9.requestEnviroment(v24)
                        end
                        local l_TintColor_0 = v2.colorCorrection.TintColor
                        v2.colorCorrection.TintColor = Color3.fromRGB(255, 70, 70)
                        v16 = v3:Create(v2.colorCorrection, v15, {
                            TintColor = l_TintColor_0
                        })
                        v16:Play()
                        v5.indicator[1]:SetAttribute("active", false)
                    end
                end)
            end
        end
    end)
end
return v0