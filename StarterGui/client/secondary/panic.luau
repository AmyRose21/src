-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

return {
    setPanicMechanic = function(v0, v1, _, v3, v4, v5, v6, v7, v8, _, v10, v11, v12) --[[ Line: 3 ]] --[[ Name: setPanicMechanic ]]
        local v13 = TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false)
        local v14 = TweenInfo.new(1.5, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false)
        local v15 = nil
        local v16 = nil
        local v17 = false
        local l_FieldOfView_0 = v4.FieldOfView
        local _ = {}
        local v20 = nil
        v20 = v7.Stepped:Connect(function() --[[ Line: 28 ]]
            -- upvalues: v6 (copy), v0 (copy), v4 (copy), v1 (copy), v17 (ref), v5 (copy), v10 (copy), v7 (copy), v11 (copy), v12 (copy), v3 (copy), v15 (ref), v8 (copy), v13 (copy), l_FieldOfView_0 (copy), v16 (ref), v14 (copy)
            if v6:HasTag(v0, "alive") or v6:HasTag(v0, "downed") then
                for _, v22 in pairs(v6:GetTagged("morphed")) do
                    if not v6:HasTag(v22, "alive") and not v6:HasTag(v22, "exe") and not v6:HasTag(v22, "downed") then
                        local l_HumanoidRootPart_0 = v22:WaitForChild("HumanoidRootPart")
                        local _, v25 = v4:WorldToScreenPoint(l_HumanoidRootPart_0.Position)
                        if (v1.Position - l_HumanoidRootPart_0.Position).Magnitude <= 15 and v25 and v17 == false then
                            if v22:FindFirstChild("panicTimer") == nil then
                                local l_NumberValue_0 = Instance.new("NumberValue")
                                l_NumberValue_0.Name = "panicTimer"
                                l_NumberValue_0.Value = 10
                                l_NumberValue_0.Parent = v22
                            end
                            local l_panicTimer_0 = v22:WaitForChild("panicTimer")
                            if l_panicTimer_0.Value > 0 then
                                v5.muffled.Enabled = true
                                v10.soundEffects.muffled.Enabled = true
                                local v28 = nil
                                local v29 = nil
                                local v30 = false
                                do
                                    local l_v28_0, l_v29_0, l_v30_0 = v28, v29, v30
                                    l_v28_0 = v7.Stepped:Connect(function() --[[ Line: 85 ]]
                                        -- upvalues: l_v30_0 (ref), l_panicTimer_0 (copy)
                                        if l_v30_0 == false then
                                            l_v30_0 = true
                                            if l_panicTimer_0.Value > 0 then
                                                local l_l_panicTimer_0_0 = l_panicTimer_0
                                                l_l_panicTimer_0_0.Value = l_l_panicTimer_0_0.Value - 1
                                            end
                                            task.wait(1)
                                            l_v30_0 = false
                                        end
                                    end)
                                    v17 = true
                                    v11.panic:Play()
                                    v12.createImage("panicBorder", "rbxassetid://" .. 15902674337, Color3.fromRGB(0, 0, 0), 0, true)
                                    local _ = v3.Contrast
                                    v15 = v8:Create(v4, v13, {
                                        FieldOfView = l_FieldOfView_0 + 10
                                    })
                                    v16 = v8:Create(v11.panic, v13, {
                                        Volume = 5
                                    })
                                    v16:Play()
                                    v15:Play()
                                    l_v29_0 = v7.Stepped:Connect(function() --[[ Line: 129 ]]
                                        -- upvalues: v4 (ref), v22 (copy), v1 (ref), l_panicTimer_0 (copy), v12 (ref), v5 (ref), v10 (ref), v17 (ref), v15 (ref), v8 (ref), v14 (ref), l_FieldOfView_0 (ref), v16 (ref), v11 (ref), l_v28_0 (ref), l_v29_0 (ref)
                                        local _, v37 = v4:WorldToScreenPoint(v22.HumanoidRootPart.Position)
                                        if not v37 or (v1.Position - v22.HumanoidRootPart.Position).Magnitude >= 15 or l_panicTimer_0.Value <= 0 or v22.Parent == nil then
                                            if l_panicTimer_0.Value > 0 and l_panicTimer_0.Value < 4 then
                                                l_panicTimer_0.Value = 4
                                            end
                                            v12.removeImage("panicBorder", true, true)
                                            v5.muffled.Enabled = false
                                            v10.soundEffects.muffled.Enabled = false
                                            task.delay(2, function() --[[ Line: 153 ]]
                                                -- upvalues: v17 (ref)
                                                v17 = false
                                            end)
                                            v15 = v8:Create(v4, v14, {
                                                FieldOfView = l_FieldOfView_0
                                            })
                                            v15:Play()
                                            v16 = v8:Create(v11.panic, v14, {
                                                Volume = 0
                                            })
                                            v16:Play()
                                            l_v28_0:Disconnect()
                                            l_v28_0 = nil
                                            l_v29_0:Disconnect()
                                            l_v29_0 = nil
                                        end
                                    end)
                                end
                            end
                        end
                    end
                end
            end
        end)
    end
}