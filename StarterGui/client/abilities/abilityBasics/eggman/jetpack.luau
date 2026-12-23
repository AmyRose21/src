-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local v0 = {}
v0.setJetpack = function(v1, _, v3, v4, v5, _, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18)
    local l_bar_0 = v15:WaitForChild("bar")
    local l_bind_0 = l_bar_0:WaitForChild("bind")
    local l_stains_0 = l_bar_0.stains
    local l_charge_0 = l_bar_0.bar.charge
    local v23 = TweenInfo.new(0.03, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
    local v24 = nil
    local v25 = false
    local v26 = 0
    local v27 = false
    local v28 = nil
    local v29 = nil
    local v30 = nil
    local v31 = nil
    local v32 = nil

    v0.jetpack = function(v33)
        if v33 == Enum.UserInputState.Begin and v14.checkForCooldowns(v9, "eggmanJetpackCooldown") == false and v12.turret[1]:GetAttribute("active") == false and not v13.turretPlaced.IsPlaying then
            v14.secureLocalCooldowns(v9, "eggmanJetpackCooldown")
            v0.callJetpack()
        end
    end
    
    v0.callJetpack = function()
        v12.jetpack[1]:SetAttribute("active", true)
        v11:FireServer("jetpack")
        
        task.delay(4, function()
            v12.jetpack[1]:SetAttribute("active", false)
        end)
    end
    
    v0.useJetpack = function() end
    
    v0.cancelJetpack = function() 
        v12.jetpack[1]:SetAttribute("active", false)
    end

    v29 = v16.ChildAdded:Connect(function(v45)
        if v45.Name == "jetpackTimer" and v45.Parent ~= nil then
            local v46 = nil
            local v47 = nil
            v12.jetpack[1].abilityText.Text = v45.Value
            v46 = v45:GetPropertyChangedSignal("Value"):Connect(function()
                v12.jetpack[1].abilityText.Text = v45.Value
            end)
            local l_v46_0, l_v47_0 = v46, v47
            l_v47_0 = v45.Destroying:Connect(function()
                l_v47_0:Disconnect()
                l_v47_0 = nil
                l_v46_0:Disconnect()
                l_v46_0 = nil
                if v25 == false then
                    v0.cancelJetpack()
                end
                v12.jetpack[1].abilityText.Text = ""
            end)
        end
    end)

    v32 = v1.Died:Connect(function()
        v5:UnbindAction("useJetpack")
    end)
end
return v0