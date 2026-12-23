local v0 = {}
function v0.setPush(v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15)
    local v16 = v8:Create(v2, TweenInfo.new(0.2, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, true, 0), {
        FieldOfView = 110
	})
	
	function v0.push(v17)
		if v17 == Enum.UserInputState.Begin and v12.checkForCooldowns(v3, "metalsonicPushCooldown") == false and v10.grapple[1]:GetAttribute("active") == false then
			if not v7:HasTag(v1, "pushing") then
				v11:FireServer("push")
				v0.callPush()
			end
        end
	end
	
	function v0.callPush()
        v15:SetAttribute("muteFootstepSounds", true)
        v16:Play()
        local v18 = {}
        local l_LinearVelocity_0 = Instance.new("LinearVelocity")
        l_LinearVelocity_0.Name = "pushBoost"
        l_LinearVelocity_0.Attachment0 = v4:FindFirstChildOfClass("Attachment")
        l_LinearVelocity_0.ForceLimitMode = Enum.ForceLimitMode.PerAxis
		l_LinearVelocity_0.MaxAxesForce = Vector3.new(50000, 0, 50000, 0)
        l_LinearVelocity_0.Parent = v4
        v9.push:Play(0.2, nil, 3)
        v10.push[1]:SetAttribute("active", true)
        v15:SetAttribute("canJump", false)
        v12.setHitbox(v13, "mainHitbox", {
            v14.torso.pushHitbox
        }, false, v18)
        if v5.MoveDirection ~= Vector3.new(0, 0, 0, 0) then
            l_LinearVelocity_0.VectorVelocity = v5.MoveDirection * 55
        else
            l_LinearVelocity_0.VectorVelocity = v4.CFrame.LookVector * 55
        end
        local v20 = nil
        local v21 = nil
        v20 = l_LinearVelocity_0.Destroying:Connect(function()
            v15:SetAttribute("canJump", true)
            v15:SetAttribute("muteFootstepSounds", false)
            v10.push[1]:SetAttribute("active", false)
            v9.push:Stop(0.2)
            v12.disconnectStuff({
                v13.mainHitbox
            })
            v20:Disconnect()
            v20 = nil
            v21:Disconnect()
            v21 = nil
        end)
        v21 = v5:GetPropertyChangedSignal("MoveDirection"):Connect(function()
            if v5.MoveDirection ~= Vector3.new(0, 0, 0, 0) then
                l_LinearVelocity_0.VectorVelocity = v5.MoveDirection * 55
                return
            else
                l_LinearVelocity_0.VectorVelocity = v4.CFrame.LookVector * 55
                return
            end
        end)
        v6:AddItem(l_LinearVelocity_0, 3)
	end
	
	function v0.cancelPush()
		v15:SetAttribute("canJump", true)
		
        if v7:HasTag(v1, "pushing") then
            v11:FireServer("cancelPush")
		end
		
        if v4:FindFirstChild("pushBoost") then
            v4.pushBoost:Destroy()
        end
    end
end

return v0