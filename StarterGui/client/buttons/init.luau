-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local v0 = {}
v0.setButtons = function(v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25) --[[ Line: 3 ]] --[[ Name: setButtons ]]
    -- upvalues: v0 (copy)
    local v26 = require(script.afk)
    local v27 = require(script.settings)
    local v28 = require(script.spectate)
    local v29 = TweenInfo.new(0.05, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
    local v30 = TweenInfo.new(1, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
    local v31 = TweenInfo.new(0.05, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, true, 0)
    local v32 = {
        afkTweenSize = v8:Create(v17.afkButton.icon, v31, {
            Size = UDim2.new(1.5, 0, 1.5, 0)
        }), 
        afkTweenPosition = v8:Create(v17.afkButton.icon, v31, {
            Position = UDim2.new(-0.25, 0, -0.25, 0)
        }), 
        settingsTweenSize = v8:Create(v17.settingsButton.icon, v31, {
            Size = UDim2.new(1.5, 0, 1.5, 0)
        }), 
        settingsTweenPosition = v8:Create(v17.settingsButton.icon, v31, {
            Position = UDim2.new(-0.25, 0, -0.25, 0)
        }), 
        spectateTweenSize = v8:Create(v17.spectateButton.icon, v31, {
            Size = UDim2.new(1.5, 0, 1.5, 0)
        }), 
        spectateTweenPosition = v8:Create(v17.spectateButton.icon, v31, {
            Position = UDim2.new(-0.25, 0, -0.25, 0)
        })
    }
    v0.setButtonFeedback = function(v33) --[[ Line: 39 ]] --[[ Name: setButtonFeedback ]]
        -- upvalues: v8 (copy), v29 (copy), v6 (copy)
        local l_icon_0 = v33.icon
        local v35 = v8:Create(l_icon_0, v29, {
            Size = UDim2.new(1.2, 0, 1.2, 0)
        })
        local v36 = v8:Create(l_icon_0, v29, {
            Position = UDim2.new(-0.1, 0, -0.1, 0)
        })
        local v37 = false
        local v38 = nil
        local v39 = nil
        v38 = v33.MouseEnter:Connect(function() --[[ Line: 58 ]]
            -- upvalues: v37 (ref), v35 (ref), v36 (ref), v8 (ref), l_icon_0 (copy), v29 (ref), v6 (ref)
            if v37 == false then
                v37 = true
                v35:Cancel()
                v36:Cancel()
                v35 = v8:Create(l_icon_0, v29, {
                    Size = UDim2.new(1.2, 0, 1.2, 0)
                })
                v36 = v8:Create(l_icon_0, v29, {
                    Position = UDim2.new(-0.1, 0, -0.1, 0)
                })
                v35:Play()
                v36:Play()
                v6.soundEffects.regularSoundEffects.recharged:Play()
                l_icon_0.ImageColor3 = Color3.fromRGB(255, 255, 0)
            end
        end)
        v39 = v33.MouseLeave:Connect(function() --[[ Line: 89 ]]
            -- upvalues: v37 (ref), v35 (ref), v36 (ref), v8 (ref), l_icon_0 (copy), v29 (ref)
            if v37 == true then
                v37 = false
                v35:Cancel()
                v36:Cancel()
                v35 = v8:Create(l_icon_0, v29, {
                    Size = UDim2.new(1, 0, 1, 0)
                })
                v36 = v8:Create(l_icon_0, v29, {
                    Position = UDim2.new(0, 0, 0, 0)
                })
                v35:Play()
                v36:Play()
                l_icon_0.ImageColor3 = Color3.fromRGB(255, 255, 255)
            end
        end)
    end
    v0.activateButton = function(v40) --[[ Line: 118 ]] --[[ Name: activateButton ]]
        -- upvalues: v17 (copy), v32 (copy), v6 (copy)
        if v40 == v17.afkButton then
            v32.afkTweenSize:Play()
            v32.afkTweenPosition:Play()
        elseif v40 == v17.settingsButton then
            v32.settingsTweenSize:Play()
            v32.settingsTweenPosition:Play()
        elseif v40 == v17.spectateButton then
            v32.spectateTweenSize:Play()
            v32.spectateTweenPosition:Play()
        end
        v6.soundEffects.regularSoundEffects.buttonClick:Play()
    end
    v0.enableButton = function(v41) --[[ Line: 147 ]] --[[ Name: enableButton ]]
        -- upvalues: v8 (copy), v30 (copy), v5 (copy)
        local l_pattern_0 = v41.pattern
        local v43 = l_pattern_0.stain:Clone()
        v43.Rotation = math.random(-360, 360)
        v43.ImageColor3 = Color3.fromRGB(255, 0, 0)
        v43.Size = UDim2.new(1.5, 0, 2, 0)
        v43.Position = UDim2.new(math.random(-40, 40) / 100, 0, math.random(-40, 40) / 100, 0)
        v43.Parent = l_pattern_0
        v8:Create(v43, v30, {
            ImageTransparency = 1
        }):Play()
        v5:AddItem(v43, 1)
    end
    v0.setButtonFeedback(v11)
    v0.setButtonFeedback(v12)
    v0.setButtonFeedback(v13)
	v26.setAfkStuff(v1, require(script), v11, v14, v2, v10, v9, v7, v17, v22)
    v28.setSpectateStuff(v1, require(script), v4, v15, v17, v12, v8, v10, v9, v7, v2, v3, v20, v18, v19, v21, v22, v24)
    v27.setSettingsStuff(v1, v3, require(script), v13, v16, v17, v6, v10, v7, v22, v23, v24, v14, v25)
    v17.Visible = true
    local v44 = nil
    if v9:HasTag(v2, "selected") then
        v17.Visible = false
    end
    v44 = v9:GetInstanceAddedSignal("selected"):Connect(function(v45) --[[ Line: 199 ]]
        -- upvalues: v2 (copy), v17 (copy)
        if v45 == v2 then
            v17.Visible = false
        end
    end)
end
return v0