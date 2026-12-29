-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local v0 = {}
v0.setDownedSystem = function(v1, _, v3, v4, v5, v6, v7, _, v9, v10, v11, v12) --[[ Line: 3 ]] --[[ Name: setDownedSystem ]]
    -- upvalues: v0 (copy)
    local v13 = require(v10.shortcuts)
    local l_regular_0 = v6:WaitForChild("regular")
    local l_bind_0 = l_regular_0:WaitForChild("bind")
    local v16 = {
        l_bind_0.Size, 
        l_bind_0.Position
    }
    local v17 = {
        UDim2.new(0.11, 0, 0.106, 0), 
        UDim2.new(0.445, 0, 0.801, 0)
    }
    local v18 = nil
    local v19 = TweenInfo.new(0.05, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
    local v20 = false
    local v21 = nil
    local v22 = nil
    local v23 = nil
    local v24 = nil
    local v25 = v11.createMobileButton("move", "downed", "reviveButton", false, v6, true)
    v0.requestBoosted = function() --[[ Line: 39 ]] --[[ Name: requestBoosted ]]
        -- upvalues: v20 (ref)
        return v20
    end
    v0.setBoostedStatus = function(v26) --[[ Line: 45 ]] --[[ Name: setBoostedStatus ]]
        -- upvalues: v20 (ref)
        v20 = v26
    end
    local function v29(v27, v28) --[[ Line: 51 ]] --[[ Name: downedMovement ]]
        -- upvalues: v18 (ref), v7 (copy), l_bind_0 (copy), v19 (copy), v17 (copy), v20 (ref), v16 (copy)
        if v27 == "downed" then
            if v28 == Enum.UserInputState.Begin then
                v18 = v7:Create(l_bind_0, v19, {
                    Size = v17[1], 
                    Position = v17[2]
                })
                if v20 == false then
                    v20 = true
                end
            elseif v28 == Enum.UserInputState.End then
                v18 = v7:Create(l_bind_0, v19, {
                    Size = v16[1], 
                    Position = v16[2]
                })
            end
            if v18 ~= nil then
                v18:Play()
            end
        end
    end
    v21 = v6:GetPropertyChangedSignal("Visible"):Connect(function() --[[ Line: 81 ]]
        -- upvalues: v6 (copy), v5 (copy), v25 (copy), l_regular_0 (copy), l_bind_0 (copy), v12 (copy), v24 (ref), v29 (copy), v9 (copy)
        if v6.Visible == true then
            if v5:GetAttribute("currentActiveDevice") == "mobile" then
                v25.Visible = true
            else
                l_regular_0.Visible = true
                if v5:GetAttribute("currentActiveDevice") == "computer" then
                    l_bind_0.Image = "rbxassetid://" .. v12.requestAsset("bindIcons", "space")
                elseif v5:GetAttribute("currentActiveDevice") == "xbox" then
                    l_bind_0.Image = "rbxassetid://" .. v12.requestAsset("bindIcons", "ButtonA")
                elseif v5:GetAttribute("currentActiveDevice") == "playstation" then
                    l_bind_0.Image = "rbxassetid://" .. v12.requestAsset("bindIcons", "ButtonCross")
                end
            end
            v24 = v25.button.MouseButton1Click:Connect(function() --[[ Line: 113 ]]
                -- upvalues: v29 (ref)
                v29("downed", Enum.UserInputState.Begin)
            end)
            v9:BindActionAtPriority("downed", v29, false, 2002, Enum.KeyCode.Space, Enum.KeyCode.ButtonA)
            return
        else
            if v6.Visible == false then
                l_regular_0.Visible = false
                v25.Visible = false
                if v24 ~= nil then
                    v24:Disconnect()
                    v24 = nil
                end
                v9:UnbindAction("downed")
            end
            return
        end
    end)
    v22 = v4.ChildAdded:Connect(function(v30) --[[ Line: 143 ]]
        -- upvalues: v1 (copy), v22 (ref), v5 (copy), v6 (copy), v13 (copy), v9 (copy)
        if v30.Name == v1.Name then
            v22:Disconnect()
            v22 = nil
            local l_health_0 = v30:WaitForChild("health")
            local l_blood_0 = v30:WaitForChild("blood")
            local v33 = nil
            local v34 = nil
            local function v35() --[[ Line: 163 ]] --[[ Name: checkStats ]]
                -- upvalues: l_health_0 (copy), l_blood_0 (copy), v5 (ref), v6 (ref), v13 (ref)
                -- [S62 · KC "nota falsa"] Si este marcador esta en ILUSION (King
                -- Crimson de Amy), la vida a 0 NO la derriba a ella: es el clon el
                -- que cae. La marca la pone el servidor (StandPowers) en la carpeta
                -- del marcador de esta jugadora (el padre de la vida).
                if l_health_0.Parent ~= nil and l_health_0.Parent:GetAttribute("KCPhantom") == true then
                    return
                end
                if l_health_0.Value <= 0 and l_blood_0.Value > 0 and v5:GetAttribute("isDowned") == false then
                    v5:SetAttribute("isDowned", true)
                    v5:SetAttribute("isDead", false)
                    v6.Visible = true
                    v5:SetAttribute("playerOffset", -4)
                    return
                elseif l_health_0.Value > 0 and v5:GetAttribute("isDowned") == true then
                    v5:SetAttribute("isDowned", false)
                    v5:SetAttribute("isDead", false)
                    v6.Visible = false
                    v13.setDefaultOffset()
                    return
                else
                    if l_health_0.Value <= 0 and l_blood_0.Value <= 0 then
                        v5:SetAttribute("isDowned", false)
                        v5:SetAttribute("isDead", true)
                        v6.Visible = false
                        v5:SetAttribute("playerOffset", -4)
                    end
                    return
                end
            end
            v33 = l_health_0:GetPropertyChangedSignal("Value"):Connect(v35)
            v34 = l_blood_0:GetPropertyChangedSignal("Value"):Connect(function() --[[ Line: 204 ]]
                -- upvalues: v35 (copy), l_blood_0 (copy), v6 (ref), v9 (ref)
                v35()
                if l_blood_0.Value <= 80 and v6.Visible == true then
                    v6.Visible = false
                    v9:UnbindAction("downed")
                end
            end)
        end
    end)
    v23 = v3.Died:Connect(function() --[[ Line: 223 ]]
        -- upvalues: v23 (ref), v9 (copy)
        v23:Disconnect()
        v23 = nil
        v9:UnbindAction("downed")
    end)
end
return v0