-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local v0 = {}
v0.setGrapple = function(v1, v2, v3, v4, v5, v6, v7, v8, _, v10, v11, v12, _, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24) --[[ Line: 3 ]] --[[ Name: setGrapple ]]
    -- upvalues: v0 (copy)
	local hasFired = false
    local v25 = nil
    local v26 = nil
    local v27 = nil
    local v28 = v18.createMobileButton("cancelCannon", "metalsonicGrapple", "button3", false, nil, true)
    local v29 = v18.createMobileButton("switchCannon", "tailsCannonSwitch", "button4", false, nil, true)
    local l_actionText_0 = v23:WaitForChild("actionText")
    local l_hintText_0 = v23:WaitForChild("hintText")
    local v32 = nil
    local v33 = nil
    v28.button.message.Text = "CANCEL"
    v29.button.message.Text = "SWITCH"
    v0.grapple = function(v34) --[[ Line: 36 ]] --[[ Name: grapple ]]
        -- upvalues: v20 (copy), v14 (copy), v1 (copy), v0 (ref)
        if v34 == Enum.UserInputState.Begin and v20.push[1]:GetAttribute("active") == false and v20.grapple[1]:GetAttribute("active") == false and v14.checkForCooldowns(v1, "metalsonicGrappleCooldown") == false then
            v14.secureLocalCooldowns(v1, "metalsonicGrappleCooldown")
            v0.callGrapple()
        end
    end
    v0.callGrapple = function() --[[ Line: 56 ]] --[[ Name: callGrapple ]]
        -- upvalues: v8 (copy), v2 (copy), l_actionText_0 (copy), v15 (copy), v16 (copy), v19 (copy), v20 (copy), v11 (copy), v0 (ref), v25 (ref), v7 (copy), v32 (ref), v28 (copy), v29 (copy), l_hintText_0 (copy), v23 (copy), v33 (ref), v17 (copy), v10 (copy), v14 (copy)
		hasFired = false
        v8:FireServer("equipGrapple")
        if v2:GetAttribute("currentActiveDevice") == "computer" then
            l_actionText_0.Visible = true
            l_actionText_0.bind.Image = "rbxassetid://" .. v15.requestAsset("bindIcons", "Q")
        elseif v2:GetAttribute("currentActiveDevice") == "xbox" or v2:GetAttribute("currentActiveDevice") == "playstation" then
            l_actionText_0.Visible = true
            if v2:GetAttribute("currentActiveDevice") == "xbox" then
                l_actionText_0.bind.Image = "rbxassetid://" .. v15.requestAsset("bindIcons", "ButtonB")
            elseif v2:GetAttribute("currentActiveDevice") == "playstation" then
                l_actionText_0.bind.Image = "rbxassetid://" .. v15.requestAsset("bindIcons", "ButtonCircle")
            end
        end
        if v2:GetAttribute("currentActiveDevice") == "mobile" then
            v16.activateShiftLock()
        elseif v2:GetAttribute("currentActiveDevice") == "xbox" or v2:GetAttribute("currentActiveDevice") == "playstation" then
            v16.activateShiftLock()
        elseif v2:GetAttribute("currentActiveDevice") == "computer" then
            v16.activateLookAtMouse()
        end
        v19.grappleIdle:Play(0.2)
        v2:SetAttribute("canRun", false)
        v2:SetAttribute("canJump", false)
        v20.grapple[1]:SetAttribute("active", true)
        v11:BindActionAtPriority("cancelGrapple", v0.cancelGrappleBind, false, 2002, Enum.KeyCode.Q, Enum.KeyCode.ButtonB)
        if v2:GetAttribute("currentActiveDevice") == "computer" then
            v25 = v7.Button1Down:Connect(function() --[[ Line: 119 ]]
                -- upvalues: v0 (ref)
                v0.shootGrapple("shootGrapple", Enum.UserInputState.Begin)
            end)
            return
        elseif v2:GetAttribute("currentActiveDevice") == "xbox" or v2:GetAttribute("currentActiveDevice") == "playstation" then
            v11:BindActionAtPriority("shootGrapple", v0.shootGrapple, false, 2002, Enum.KeyCode.ButtonR2)
            return
        else
            if v2:GetAttribute("currentActiveDevice") == "mobile" then
                v32 = v28.button.MouseButton1Click:Connect(function() --[[ Line: 135 ]]
                    -- upvalues: v0 (ref)
                    v0.cancelGrapple("cancelGrapple", Enum.UserInputState.Begin)
                end)
                v29.Visible = true
                v28.Visible = true
                l_hintText_0.Visible = true
                if v23.Parent:FindFirstChild("crosshair") == nil then
                    l_hintText_0.Text = "TAP TO SHOOT"
                else
                    l_hintText_0.Text = "TAP TO SHOOT (AT CROSSHAIR)"
                end
                v33 = v29.button.MouseButton1Click:Connect(function() --[[ Line: 159 ]]
                    -- upvalues: v23 (ref), v17 (ref), l_hintText_0 (ref)
                    if v23.Parent:FindFirstChild("crosshair") == nil then
                        v17.createCrosshair("cannonCrosshair")
                        l_hintText_0.Text = "TAP TO SHOOT (AT CROSSHAIR)"
                        return
                    else
                        v17.destroyAllCrosshairs()
                        l_hintText_0.Text = "TAP TO SHOOT"
                        return
                    end
                end)
                v25 = v10.TouchTapInWorld:Connect(function(v35, v36) --[[ Line: 177 ]]
                    -- upvalues: v14 (ref), v0 (ref)
                    if v14.verifyTap(v35, v36) ~= nil then
                        v0.shootGrapple("shootGrapple", Enum.UserInputState.Begin, v35)
                    end
                end)
            end
            return
        end
    end
    v0.cancelGrapple = function() --[[ Line: 192 ]] --[[ Name: cancelGrapple ]]
        -- upvalues: v8 (copy), v17 (copy), v16 (copy), v33 (ref), v19 (copy), l_hintText_0 (copy), v29 (copy), v28 (copy), v2 (copy), v11 (copy), l_actionText_0 (copy), v25 (ref), v20 (copy)
        v8:FireServer("cancelGrapple")
        v17.destroyAllCrosshairs()
        v16.deactivateLookAtMouse()
        v16.deactivateShiftLock()
        if v33 ~= nil then
            v33:Disconnect()
            v33 = nil
        end
        v19.grappleIdle:Stop(0.2)
        l_hintText_0.Visible = false
        v29.Visible = false
        v28.Visible = false
        v2:SetAttribute("canRun", true)
        v2:SetAttribute("canJump", true)
        v11:UnbindAction("cancelGrapple")
        v11:UnbindAction("shootGrapple")
        l_actionText_0.Visible = false
        if v25 ~= nil then
            v25:Disconnect()
            v25 = nil
        end
        v20.grapple[1]:SetAttribute("active", false)
        v11:UnbindAction("shoot")
    end
    v0.cancelGrappleBind = function(v37, v38) --[[ Line: 254 ]] --[[ Name: cancelGrappleBind ]]
        -- upvalues: v0 (ref)
        if v37 == "cancelGrapple" and v38 == Enum.UserInputState.Begin then
            v0.cancelGrapple()
        end
    end
    v0.shootGrapple = function(v39, v40, v41) --[[ Line: 265 ]] --[[ Name: shootGrapple ]]
        -- upvalues: v6 (copy), v4 (copy), v25 (ref), v19 (copy), v14 (copy), v21 (copy), v2 (copy), v7 (copy), v5 (copy), v23 (copy), v12 (copy), v22 (copy), v3 (copy), v8 (copy), v0 (ref)
        if v39 == "shootGrapple" and v40 == Enum.UserInputState.Begin and v6.CameraSubject == v4 then
		
			if hasFired then return end
            hasFired = true
			
			
            if v25 ~= nil then
                v25:Disconnect()
                v25 = nil
            end
            v19.grappleIdle:Stop(0.2)
            v19.grapple:Play(0.1)
            local v42 = nil
            local v43 = v14.requestRaycastParams(v21)
            v42 = if v41 ~= nil and v2:GetAttribute("currentActiveDevice") == "mobile" then v6:ViewportPointToRay(v41.X, v41.Y) else v7.UnitRay
            local v44 = v42.Direction * 100
            local v45 = Ray.new(v42.Origin, v44)
            local v46 = workspace:Raycast(v42.Origin, v44, v43)
            local l_Magnitude_0 = (v45.Direction * 100 - v5.Position).Magnitude
            local v48 = nil
            local v49 = nil
            local l_Parent_0 = v23.Parent
            if l_Parent_0:FindFirstChild("crosshair") then
                local l_crosshair_0 = l_Parent_0.crosshair
                local l_AbsolutePosition_0 = l_crosshair_0.AbsolutePosition
                local v53 = l_crosshair_0.AbsoluteSize.X / 2
                local v54 = l_crosshair_0.AbsoluteSize.Y / 2
                local v55 = v6:ScreenPointToRay(l_AbsolutePosition_0.X + v53, l_AbsolutePosition_0.Y + v54)
                local v56 = Ray.new(v55.Origin, v55.Direction * 100)
                v42 = v55
                v44 = v42.Direction * 100
                v45 = v56
                v46 = workspace:Raycast(v42.Origin, v44, v43)
                l_Magnitude_0 = (v45.Direction * 100 - v5.Position).Magnitude
            end
            if v46 ~= nil then
                v48 = v46.Position
                l_Magnitude_0 = (v48 - v5.Position).Magnitude
                local l_Instance_0 = v46.Instance
                if l_Instance_0.Name == "collision" and l_Instance_0.Parent.Parent then
                    local l_Parent_1 = l_Instance_0.Parent.Parent
                    if v12:HasTag(l_Parent_1, "exe") and not v12:HasTag(l_Parent_1, "stunned") then
                        v49 = l_Parent_1
                    end
                end
            else
                v48 = v45.Direction * 100
            end
            local v59 = require(v22.shortcuts).setGrappleProjectile(v3, v48, l_Magnitude_0, v49, true, true)
            local v60 = v14.checkForTargetsInTheWay(v59)
            if v60[1] ~= nil then
                v49 = v60[1]
                v48 = v60[2]
                l_Magnitude_0 = v60[3]
            end
            v8:FireServer("grapple", v49, v48)
            require(v22.shortcuts).setGrappleProjectile(v3, v48, l_Magnitude_0, v49, false, false)
            v0.cancelGrapple("cancelGrapple", Enum.UserInputState.Begin)
        end
    end
    v26 = v24.ChildAdded:Connect(function(v61) --[[ Line: 404 ]]
        -- upvalues: v16 (copy), v12 (copy), v19 (copy)
        if v61.Name == "grappling" then
            if v61.Parent ~= nil then
                local v62 = nil
                local v63 = workspace:WaitForChild(v61.Value)
                v16.activateLookAtMouse(v63)
                if v12:HasTag(v63, "kolossos") then
                    v19.grappleStruggle:Play(0.2)
                else
                    v19.grappleIdle:Play(0.2)
                end
                v62 = v61.Destroying:Connect(function() --[[ Line: 432 ]]
                    -- upvalues: v19 (ref), v16 (ref), v62 (ref)
                    v19.grappleIdle:Stop(0.2)
                    v19.grappleStruggle:Stop(0.2)
                    task.delay(1, function() --[[ Line: 440 ]]
                        -- upvalues: v16 (ref)
                        v16.deactivateLookAtMouse()
                    end)
                    v62:Disconnect()
                    v62 = nil
                end)
                return
            else
                task.delay(1, function() --[[ Line: 454 ]]
                    -- upvalues: v16 (ref)
                    v16.deactivateLookAtMouse()
                end)
            end
        end
    end)
    v27 = v4.Died:Connect(function() --[[ Line: 463 ]]
        -- upvalues: v11 (copy)
        v11:UnbindAction("cancelGrapple")
    end)
end
return v0