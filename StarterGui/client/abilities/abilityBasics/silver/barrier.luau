local placeBarrier = {}
function placeBarrier.setBarrier(v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18)
	local v19 = nil
	local v20 = nil
	local v21 = nil
	local v22 = nil
	local v23 = nil
	local l_bind_0 = v15:WaitForChild("bind")

	function placeBarrier.barrier(v25)
		if v25 == Enum.UserInputState.Begin and v8.checkForCooldowns(v11, "silverBarrierCooldown") == false and v14.orb[1]:GetAttribute("active") == false then
			placeBarrier.callBarrier()
		end
	end

	local function v30(v26, v27)
		if v26 == "placeBarrier" and v27 == Enum.UserInputState.Begin then
			local v28 = v9.activateLookAtMouseOnce(true)
			if v23 ~= nil then
				v28 = v23
			end
			local v29 = v28 + Vector3.new(0, 3, 0, 0) + v28.LookVector * 4
			v13.barrier:Play(0.1, nil, 1.2)
			v4:FireServer("placeBarrier", v29)
			v7:UnbindAction("placeBarrier")
			placeBarrier.cancelBarrier()
		end
	end

	function placeBarrier.callBarrier()
		if v18:FindFirstChild("fakeBarrier") then
			return
		end

		local v31 = v17.barrier:Clone()
		v31.Color = Color3.fromRGB(0, 255, 0)
		v31.Name = "fakeBarrier"
		v31.Transparency = 0.5
		v31.Parent = v18

		v23 = nil
		v4:FireServer("barrier")
		v14.barrier[1]:SetAttribute("active", true)

		if v12:GetAttribute("currentActiveDevice") ~= "mobile" then
			v9.activateLookAtMouse()
			l_bind_0.Visible = true

			if v12:GetAttribute("currentActiveDevice") == "computer" then
				l_bind_0.bind.Image = "rbxassetid://" .. v10.requestAsset("bindIcons", "click")
			elseif v12:GetAttribute("currentActiveDevice") == "xbox" then
				l_bind_0.bind.Image = "rbxassetid://" .. v10.requestAsset("bindIcons", "ButtonRT")
			elseif v12:GetAttribute("currentActiveDevice") == "playstation" then
				l_bind_0.bind.Image = "rbxassetid://" .. v10.requestAsset("bindIcons", "ButtonR2")
			end

			v20 = v1.Button1Down:Connect(function()
				v30("placeBarrier", Enum.UserInputState.Begin)
			end)

			v7:BindActionAtPriority("placeBarrier", v30, false, 2003, Enum.KeyCode.ButtonR2)
		else
			v9.activateShiftLock()

			v20 = v6.TouchTapInWorld:Connect(function(v32, v33)
				if v8.verifyTap(v32, v33) ~= nil then
					v23 = v2.CFrame
					
					v30("placeBarrier", Enum.UserInputState.Begin)
				end
			end)
		end

		v21 = v5.RenderStepped:Connect(function()
			local v34 = nil
			v34 = if v12:GetAttribute("currentActiveDevice") == "computer" then v9.activateLookAtMouseOnce(true) else v2.CFrame
			v31.CFrame = v34 + Vector3.new(0, 3, 0, 0) + v34.LookVector * 4
		end)
	end

	function placeBarrier.cancelBarrier()
		v7:UnbindAction("placeBarrier")
		v4:FireServer("cancelBarrier")

		if v18:FindFirstChild("fakeBarrier") then
			v18.fakeBarrier:Destroy()
		end

		if v20 ~= nil then
			v20:Disconnect()
			v20 = nil
		end

		if v21 ~= nil then
			v21:Disconnect()
			v21 = nil
		end

		v14.barrier[1]:SetAttribute("active", false)

		v9.deactivateLookAtMouse()
		v9.deactivateShiftLock()

		l_bind_0.Visible = false
	end

	v22 = v16.ChildAdded:Connect(function(child)
		if child.Name == "barrierTimer" and child.Parent ~= nil then
			local v36 = nil
			local v37 = nil
			v14.barrier[1].abilityText.Text = child.Value
			v36 = child:GetPropertyChangedSignal("Value"):Connect(function()
				v14.barrier[1].abilityText.Text = child.Value
			end)
			do
				local l_v36_0, l_v37_0 = v36, v37
				l_v37_0 = child.Destroying:Connect(function()
					l_v37_0:Disconnect()
					l_v37_0 = nil
					l_v36_0:Disconnect()
					l_v36_0 = nil
					placeBarrier.cancelBarrier()
					v14.barrier[1].abilityText.Text = ""
				end)
			end
		end
	end)

	v19 = v3.Died:Connect(function()
		v7:UnbindAction("placeBarrier")
	end)
end

return placeBarrier