-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local v0 = {}
v0.setInvisibility = function(v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14) --[[ Line: 3 ]] --[[ Name: setInvisibility ]]
    -- upvalues: v0 (copy)
    local v15 = TweenInfo.new(1, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
    local v16 = nil
    local v17 = nil
    local v18 = nil
    local v19 = nil
    v0.invisibility = function(v20) --[[ Line: 18 ]] --[[ Name: invisibility ]]
        -- upvalues: v4 (copy), v1 (copy), v13 (copy), v5 (copy), v8 (copy), v2 (copy), v0 (ref), v7 (copy)
        if v20 == Enum.UserInputState.Begin then
            if not v4:HasTag(v1, "invisible") and v13.checkForCooldowns(v5, "sonicExeInvisibilityCooldown") == false then
                if v8.attack[1]:GetAttribute("active") == false and v8.spindash[1]:GetAttribute("active") == false and v2:FindFirstChild("knockback") == nil then
                    v0.callInvisibility()
                    v13.secureLocalCooldowns(v5, "sonicExeInvisibilityCooldown")
                    v7:FireServer("invisibility")
                    return
                end
            elseif v4:HasTag(v1, "invisible") then
                v7:FireServer("visible")
            end
        end
    end
    v0.callInvisibility = function() --[[ Line: 50 ]] --[[ Name: callInvisibility ]]
        -- upvalues: v0 (ref), v16 (ref), v3 (copy), v14 (copy), v15 (copy), v8 (copy), v17 (ref), v12 (copy), v11 (copy), v9 (copy)
        v0.hidePlayer(nil, 0.99)
        v16 = v3:Create(v14.colorCorrection, v15, {
            Saturation = -1
        })
        v16:Play()
        v8.attack[1].Visible = false
        v8.decoy[1].Visible = true
        v17 = v14.colorCorrection:GetPropertyChangedSignal("Saturation"):Connect(function() --[[ Line: 67 ]]
            -- upvalues: v16 (ref), v14 (ref)
            if v16.PlaybackState == Enum.PlaybackState.Completed then
                v14.colorCorrection.Saturation = -1
            end
        end)
        v12.whispers:Play()
        v11.muffled.Enabled = true
        v9.createImage("invisibilityBorder", "rbxassetid://15629026059", Color3.fromRGB(0, 0, 0), 0, true)
        v8.invisibility[1]:SetAttribute("active", true)
    end
    v0.cancelInvisibility = function() --[[ Line: 91 ]] --[[ Name: cancelInvisibility ]]
        -- upvalues: v7 (copy), v16 (ref), v10 (copy), v8 (copy), v12 (copy), v11 (copy), v9 (copy), v13 (copy), v17 (ref)
        v7:FireServer("visible")
        if v16 ~= nil then
            v16:Cancel()
        end
        local v21 = v10.findCurrentMap()
        v10.requestEnviroment(v21)
        v8.attack[1].Visible = true
        v8.decoy[1].Visible = false
        v12.whispers:Stop()
        v11.muffled.Enabled = false
        v9.removeImage("invisibilityBorder", true)
        v8.invisibility[1]:SetAttribute("active", false)
        v8.invisibility[1].abilityText.Text = ""
        v13.disconnectStuff({
            v17
        })
    end
v0.hidePlayer = function(v22, v23) --[[ Line: 133 ]]
        -- upvalues: v1 (copy)
        for _, v25 in pairs(v1:GetChildren()) do
            if v25.ClassName == "Folder" or v25.ClassName == "Model" then
                for _, v27 in pairs(v25:GetDescendants()) do
                    -- [MODIFICACIÓN] Lógica de Partes Físicas con exclusiones R15
                    if (v27.ClassName == "Part" or v27.ClassName == "UnionOperation" or v27.ClassName == "MeshPart") 
                    -- Exclusiones de Habilidades
                    and v27.Name ~= "collision" 
                    and v27.Name ~= "main" 
                    and v27.Name ~= "hitbox" 
                    and v27.Name ~= "grabPart" 
                    and v27.Name ~= "spindashHitbox" 
                    and v27.Name ~= "spindash" 
                    and v27.Parent.Name ~= "spindashChargeFrames"
                    
                    -- [NUEVO] Exclusiones R15 (Evita que el esqueleto se vuelva visible)
                    and v27.Name ~= "HumanoidRootPart"
                    and v27.Name ~= "UpperTorso" and v27.Name ~= "LowerTorso"
                    and not string.find(v27.Name, "UpperArm")
                    and not string.find(v27.Name, "LowerArm")
                    and not string.find(v27.Name, "Hand")
                    and not string.find(v27.Name, "UpperLeg")
                    and not string.find(v27.Name, "LowerLeg")
                    and not string.find(v27.Name, "Foot")
                    and v27.Parent.Name ~= "RigBuffer"
                    
                    and (v27.Transparency == v22 or v22 == nil) then
                        v27.Transparency = v23
                    
                    -- Lógica de Sangre (Decals y Texturas)
                    elseif (v27.ClassName == "Decal" or v27.ClassName == "Texture") and v27.Name == "blood" then
                        if v23 > 0.5 then -- Hacia Invisible
                            v27.Transparency = 1
                        else -- Hacia Visible
                            v27.Transparency = 0
                        end
                    end
                end
            end
        end
    end
    v18 = v2.ChildAdded:Connect(function(v28) --[[ Line: 166 ]]
        -- upvalues: v0 (ref)
        if v28.Name == "knockback" then
            v0.cancelInvisibility()
        end
    end)
    v19 = v6.ChildAdded:Connect(function(v29) --[[ Line: 177 ]]
        -- upvalues: v0 (ref), v8 (copy), v13 (copy)
        if v29.Name == "invisibilityTimer" then
            if v29.Parent ~= nil then
                v0.hidePlayer(nil, 0.99)
                local v30 = nil
                local v31 = nil
                v30 = v29:GetPropertyChangedSignal("Value"):Connect(function() --[[ Line: 192 ]]
                    -- upvalues: v8 (ref), v29 (copy)
                    v8.invisibility[1].abilityText.Text = v29.Value
                end)
                v8.invisibility[1].abilityText.Text = v29.Value
                v31 = v29.Destroying:Connect(function() --[[ Line: 201 ]]
                    -- upvalues: v0 (ref), v13 (ref), v30 (ref), v31 (ref)
                    v0.cancelInvisibility()
                    v13.disconnectStuff({
                        v30, 
                        v31
                    })
                end)
                return
            else
                v0.cancelInvisibility()
            end
        end
    end)
end
return v0