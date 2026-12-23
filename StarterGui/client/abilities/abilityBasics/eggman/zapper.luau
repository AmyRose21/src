-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local v0 = {}
v0.setZapper = function(v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21) --[[ Line: 3 ]] --[[ Name: setZapper ]]
    -- upvalues: v0 (copy)
    local v22 = v19.createMobileButton("switchZapper", "tailsCannonSwitch", "button4", false, nil, true)
    local l_hintText_0 = v21:WaitForChild("hintText")
    local v24 = nil
    local v25 = nil
    local v26 = nil
    local v27 = nil
    local v28 = nil
    v22.button.message.Text = "SWITCH"
    v0.zapper = function(v29) --[[ Line: 25 ]] --[[ Name: zapper ]]
		-- upvalues: v13 (copy), v15 (copy), v7 (copy), v0 (ref)
        if v29 == Enum.UserInputState.Begin and v13.zapper[1]:GetAttribute("active") == false and v13.turret[1]:GetAttribute("active") == false and v15.checkForCooldowns(v7, "eggmanZapperCooldown") == false then
			v0.callZapper()
        end
    end
    v0.callZapper = function() --[[ Line: 43 ]] --[[ Name: callZapper ]]
        -- upvalues: v13 (copy), v14 (copy), v12 (copy)
        v13.zapper[1]:SetAttribute("active", true)
        v14.zapperIdle:Play(0.2)
        v12:FireServer("zapper")
    end
    v0.setZapperShootingState = function(v30, v31, v32) --[[ Line: 56 ]] --[[ Name: setZapperShootingState ]]
        -- upvalues: v15 (copy), v17 (copy), v6 (copy), v1 (copy), v2 (copy), v3 (copy), v21 (copy), v5 (copy), v10 (copy), v16 (copy), v12 (copy), v14 (copy), v0 (ref)
        if v30 == "shootZapper" and v31 == Enum.UserInputState.Begin then
            local v33 = nil
            local v34 = v15.requestRaycastParams(v17)
            v33 = if v32 ~= nil and v6:GetAttribute("currentActiveDevice") == "mobile" then v1:ViewportPointToRay(v32.X, v32.Y) else v2.UnitRay
            local v35 = v33.Direction * 250
            local v36 = Ray.new(v33.Origin, v35)
            local v37 = workspace:Raycast(v33.Origin, v35, v34)
            local l_Magnitude_0 = (v36.Direction * 250 - v3.Head.Position).Magnitude
            local v39 = nil
            local v40 = nil
            local l_Parent_0 = v21.Parent
            if l_Parent_0:FindFirstChild("crosshair") then
                local l_crosshair_0 = l_Parent_0.crosshair
                local l_AbsolutePosition_0 = l_crosshair_0.AbsolutePosition
                local v44 = l_crosshair_0.AbsoluteSize.X / 2
                local v45 = l_crosshair_0.AbsoluteSize.Y / 2
                local v46 = v1:ScreenPointToRay(l_AbsolutePosition_0.X + v44, l_AbsolutePosition_0.Y + v45)
                local v47 = Ray.new(v46.Origin, v46.Direction * 250)
                v33 = v46
                v35 = v33.Direction * 250
                v36 = v47
                v37 = workspace:Raycast(v33.Origin, v35, v34)
                l_Magnitude_0 = (v36.Direction * 250 - v5.Position).Magnitude
            end
            if v37 ~= nil then
                v39 = v37.Position
                l_Magnitude_0 = (v39 - v3.Head.Position).Magnitude
                local l_Instance_0 = v37.Instance
                if l_Instance_0.Name == "collision" and l_Instance_0.Parent.Parent then
                    local l_Parent_1 = l_Instance_0.Parent.Parent
                    v40 = if v10:HasTag(l_Parent_1, "exe") then l_Parent_1 else l_Parent_1
                end
            else
                v39 = v36.Direction * 250
            end
            local v50 = require(v16.shortcuts).setZapperLaser(v3, v39, l_Magnitude_0, v40, true, true)
            local v51 = v15.checkForTargetsInTheWay(v50)
            if v51[1] ~= nil then
                v40 = v51[1]
                v39 = v51[2]
                l_Magnitude_0 = v51[3]
            end
            require(v16.shortcuts).setZapperLaser(v3, v39, l_Magnitude_0, v40, false, false)
            v12:FireServer("shootZapper", v40, v39)
            v14.zapper:Play(0.1)
            v0.cancelZapper()
        end
    end
    v0.cancelZapper = function() --[[ Line: 185 ]] --[[ Name: cancelZapper ]]
        -- upvalues: v26 (ref), v25 (ref), v13 (copy), v22 (copy), l_hintText_0 (copy), v14 (copy), v18 (copy), v11 (copy), v12 (copy), v20 (copy)
        if v26 ~= nil then
            v26:Disconnect()
            v26 = nil
        end
        if v25 ~= nil then
            v25:Disconnect()
            v25 = nil
        end
        task.delay(0.1, function() --[[ Line: 204 ]]
            -- upvalues: v13 (ref)
            v13.zapper[1]:SetAttribute("active", false)
        end)
        v22.Visible = false
        l_hintText_0.Visible = false
        v14.zapperIdle:Stop(0.2)
        v18.deactivateLookAtMouse()
        v18.deactivateShiftLock()
        v11:UnbindAction("shootZapper")
        v12:FireServer("cancelZapper")
        v13.zapper[1].abilityText.Text = ""
        v20.destroyAllCrosshairs()
    end
    v24 = v8.ChildAdded:Connect(function(v52) --[[ Line: 237 ]]
        -- upvalues: v6 (copy), v18 (copy), v26 (ref), v2 (copy), v0 (ref), v11 (copy), v22 (copy), l_hintText_0 (copy), v21 (copy), v25 (ref), v20 (copy), v9 (copy), v15 (copy)
        if v52.Name == "canShoot" then
            if v6:GetAttribute("currentActiveDevice") == "computer" then
                v18.activateLookAtMouse()
                v26 = v2.Button1Down:Connect(function() --[[ Line: 248 ]]
                    -- upvalues: v0 (ref)
                    v0.setZapperShootingState("shootZapper", Enum.UserInputState.Begin)
                end)
                return
            elseif v6:GetAttribute("currentActiveDevice") == "xbox" or v6:GetAttribute("currentActiveDevice") == "playstation" then
                v18.activateLookAtMouse()
                v11:BindActionAtPriority("shootZapper", v0.setZapperShootingState, false, 2002, Enum.KeyCode.ButtonR2)
                return
            elseif v6:GetAttribute("currentActiveDevice") == "mobile" then
                v18.activateShiftLock()
                v22.Visible = true
                l_hintText_0.Visible = true
                if v21.Parent:FindFirstChild("crosshair") == nil then
                    l_hintText_0.Text = "TAP TO SHOOT"
                else
                    l_hintText_0.Text = "TAP TO SHOOT (AT CROSSHAIR)"
                end
                v25 = v22.button.MouseButton1Click:Connect(function() --[[ Line: 285 ]]
                    -- upvalues: v21 (ref), v20 (ref), l_hintText_0 (ref)
                    if v21.Parent:FindFirstChild("crosshair") == nil then
                        v20.createCrosshair("cannonCrosshair")
                        l_hintText_0.Text = "TAP TO SHOOT (AT CROSSHAIR)"
                        return
                    else
                        v20.destroyAllCrosshairs()
                        l_hintText_0.Text = "TAP TO SHOOT"
                        return
                    end
                end)
                v26 = v9.TouchTapInWorld:Connect(function(v53, v54) --[[ Line: 303 ]]
                    -- upvalues: v15 (ref), v0 (ref)
                    if v15.verifyTap(v53, v54) ~= nil then
                        v0.setZapperShootingState("shootZapper", Enum.UserInputState.Begin, v53)
                    end
                end)
            end
        end
    end)
    v27 = v8.ChildAdded:Connect(function(v55) --[[ Line: 320 ]]
        -- upvalues: v13 (copy), v0 (ref)
        if v55.Name == "zapperTimer" then
            local v56 = nil
            local v57 = nil
            v56 = v55:GetPropertyChangedSignal("Value"):Connect(function() --[[ Line: 330 ]]
                -- upvalues: v13 (ref), v55 (copy)
                v13.zapper[1].abilityText.Text = v55.Value
            end)
            v57 = v55.Destroying:Connect(function() --[[ Line: 337 ]]
                -- upvalues: v0 (ref)
                v0.cancelZapper()
            end)
        end
    end)
    v28 = v4.Died:Connect(function() --[[ Line: 345 ]]
        -- upvalues: v11 (copy)
        v11:UnbindAction("shootZapper")
    end)
end
return v0