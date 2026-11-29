local v0 = {}
v0.setTurret = function(v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21)
	local v22 = require(v4).createAbility("repairTurret", "C", "ButtonL1", "eggmanTurret", false, "empty", true)
	local v23 = v20.createMobileButton("removeTurret", "eggmanTurret", "button3", false, nil, true)
	local v24 = false
	local v25 = 8 - #v15:GetTagged("turret")
	local v26 = {
		nil,
		8
	}
	local v27 = false
	local v28 = false
	local v29 = false
	local v30 = false
	local l_Value_0 = v6.Value
	local v32 = nil
	local v33 = nil
	local v34 = nil
	local v35 = nil
	local v36 = nil
	local v37 = nil
	local v38 = nil
	local l_actionText_0 = v18:WaitForChild("actionText")
	local l_bind_0 = v18:WaitForChild("bind")
	local l_hintText_0 = v18:WaitForChild("hintText")
	local v42 = {
		l_bind_0.bind.Size,
		l_bind_0.bind.Position
	}
	local v43 = TweenInfo.new(0.05, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
	local v44 = nil
	v17.turret[1].abilityText.Text = v25
	v23.button.message.Text = "REMOVE"
	v0.turret = function(v45)
		if v45 == Enum.UserInputState.Begin and v9.FloorMaterial ~= Enum.Material.Air and v17.jetpack[1]:GetAttribute("active") == false and v16.checkForCooldowns(v5, "eggmanTurretCooldown") == false and #v15:GetTagged("turret") < 8 and not v8.turretPlaced.IsPlaying then
			v0.callTurret()
		end
	end
	v0.callTurret = function()
		local v46 = RaycastParams.new()
		v46.FilterType = Enum.RaycastFilterType.Exclude
		local excludeInstances = {}
		for _, instance in ipairs(v15:GetTagged("morphed")) do
			table.insert(excludeInstances, instance)
		end
		for _, instance in ipairs(v15:GetTagged("water")) do
			table.insert(excludeInstances, instance)
		end
		for _, instance in ipairs(v15:GetTagged("turret")) do
			table.insert(excludeInstances, instance)
		end
		v46.FilterDescendantsInstances = excludeInstances
		if workspace:Raycast(v10.Position, v10.CFrame.LookVector * 5, v46) == nil then
			local v47 = workspace:Raycast(v10.Position + v10.CFrame.LookVector * 1.025, Vector3.new(0, -10, 0), v46)
			if v47 ~= nil then
				local canPlace = true
				local placementPosition = v47.Position
				local minDistance = 8
				for _, existingTurret in ipairs(v15:GetTagged("turret")) do
					if (existingTurret:GetPivot().Position - placementPosition).Magnitude < minDistance then
						canPlace = false
						break
					end
				end
				if canPlace then
					v7:SetAttribute("canMove", false)
					v7:SetAttribute("canJump", false)
					local v48 = nil
					local v49 = nil
					v48 = v8.turretPlaced:GetMarkerReachedSignal("placed"):Connect(function()
						v3:FireServer("turret", v47.Position)
					end)
					v49 = v8.turretPlaced.Stopped:Connect(function()
						v49:Disconnect()
						v49 = nil
						v48:Disconnect()
						v48 = nil
						v7:SetAttribute("canMove", true)
						v7:SetAttribute("canJump", true)
					end)
					-- [REWORK 4] En LMS la torreta se planta mucho más rápido
					local isLMS = game:GetService("ReplicatedStorage"):GetAttribute("LMSActive") == true
					v8.turretPlaced:Play(0.2, nil, isLMS and 1.8 or 1.2)
					return
				end
			end
		end
	end
	local function v52(v50, v51)
		if v50 == "removeTurret" and v51 == Enum.UserInputState.Begin then
			v3:FireServer("removeTurret", v26[1])
		end
	end
	v0.cancelTurret = function()
	end
	local function v55()
		v14:UnbindAction("removeTurret")
		for _, v54 in pairs(v15:GetTagged("turret")) do
			if v54:FindFirstChildOfClass("Highlight") then
				v54:FindFirstChildOfClass("Highlight"):Destroy()
			end
			if v54:FindFirstChild("repairTag") then
				v54.repairTag:Destroy()
			end
			if v54.base:FindFirstChild("ClickDetector") then
				v54.base.ClickDetector:Destroy()
			end
		end
	end
	v22[1].Visible = false
	local function v85(v56, v57)
		if v56 == "repairTurret" and v57 == Enum.UserInputState.Begin and v26[1] ~= nil and v27 == false and v15:HasTag(v2, "alive") and v17.jetpack[1]:GetAttribute("active") == false and v17.zapper[1]:GetAttribute("active") == false and v9.MoveDirection == Vector3.new(0, 0, 0, 0) then
			v14:BindActionAtPriority("removeTurret", v52, false, 2002, Enum.KeyCode.Q, Enum.KeyCode.ButtonB)
			v27 = true
			v17.turret[1]:SetAttribute("active", true)
			v22[1].Visible = false
			local v58 = v26[1]
			local l_health_0 = v58:WaitForChild("settings"):WaitForChild("health")
			local function v62(v60, v61)
				if v60 == "repairThisTurret" and v61 == Enum.UserInputState.Begin then
					v44 = v13:Create(l_bind_0.bind, v43, {
						Size = UDim2.new(0.456, 0, 1.476, 0),
						Position = UDim2.new(0.269, 0, -0.283, 0)
					})
					v44:Play()
					if v28 == false then
						v28 = true
						if l_health_0.Value < 100 then
							v8.repairing:Play(0.1, nil, 1.3)
						end
						v3:FireServer("repairTurret", v58)
						task.wait(0.1)
						v28 = false
						return
					end
				elseif v60 == "repairThisTurret" and v61 == Enum.UserInputState.End then
					v44 = v13:Create(l_bind_0.bind, v43, {
						Size = v42[1],
						Position = v42[2]
					})
					v44:Play()
				end
			end
			local v63 = v21.turretRadius:Clone()
			v63.CFrame = v58:GetPivot() * CFrame.Angles(-1.5707963267948966, 0, 0)
			v63.Parent = v58
			local l_Position_0 = v10.Position
			local l_Position_1 = v58.PrimaryPart.Position
			v10.CFrame = CFrame.new(l_Position_0, (Vector3.new(l_Position_1.X, l_Position_0.Y, l_Position_1.Z)))
			local v66 = nil
			local v67 = nil
			local v68 = nil
			local v69 = nil
			local v70 = nil
			local v71 = nil
			local v72 = nil
			v8.repair:Play(0.2, nil, 0.7)
			do
				local l_v62_0, l_v66_0, l_v67_0, l_v68_0, l_v69_0, l_v70_0, l_v71_0, l_v72_0 = v62, v66, v67, v68, v69, v70, v71, v72
				local function v81()
					l_v62_0 = nil
					l_v66_0:Disconnect()
					l_v66_0 = nil
					l_v67_0:Disconnect()
					l_v67_0 = nil
					l_v68_0:Disconnect()
					l_v68_0 = nil
					l_v69_0:Disconnect()
					l_v69_0 = nil
					l_v70_0:Disconnect()
					l_v70_0 = nil
					l_v71_0:Disconnect()
					l_v71_0 = nil
					l_v72_0:Disconnect()
					l_v72_0 = nil
					if v32 ~= nil then
						v32:Disconnect()
						v32 = nil
					end
					v63:Destroy()
					v23.Visible = false
					v8.repair:Stop(0.2)
					l_bind_0.Visible = false
					l_actionText_0.Visible = false
					l_hintText_0.Visible = false
					l_bind_0.bind.Size = v42[1]
					l_bind_0.bind.Position = v42[2]
					if v7:GetAttribute("currentActiveDevice") == "mobile" and v26[1] ~= nil and v26[1].Parent ~= nil then
						v22[1].Visible = true
					end
					v27 = false
					v26[1] = nil
					v17.turret[1]:SetAttribute("active", false)
					v14:UnbindAction("repairThisTurret")
					v14:UnbindAction("removeTurret")
				end
				if v7:GetAttribute("currentActiveDevice") ~= "mobile" then
					l_bind_0.Visible = true
					l_actionText_0.Visible = true
					l_actionText_0.Text = "REMOVE TURRET"
					if v7:GetAttribute("currentActiveDevice") == "computer" then
						l_bind_0.bind.Image = "rbxassetid://" .. v19.requestAsset("bindIcons", "click")
						l_actionText_0.bind.Image = "rbxassetid://" .. v19.requestAsset("bindIcons", "Q")
					elseif v7:GetAttribute("currentActiveDevice") == "xbox" then
						l_bind_0.bind.Image = "rbxassetid://" .. v19.requestAsset("bindIcons", "ButtonY")
						l_actionText_0.bind.Image = "rbxassetid://" .. v19.requestAsset("bindIcons", "ButtonB")
					elseif v7:GetAttribute("currentActiveDevice") == "playstation" then
						l_bind_0.bind.Image = "rbxassetid://" .. v19.requestAsset("bindIcons", "ButtonTriangle")
						l_actionText_0.bind.Image = "rbxassetid://" .. v19.requestAsset("bindIcons", "ButtonCircle")
					end
					l_v66_0 = v1.Button1Down:Connect(function()
						l_v62_0("repairThisTurret", Enum.UserInputState.Begin)
					end)
					v14:BindActionAtPriority("repairThisTurret", l_v62_0, false, 2004, Enum.KeyCode.ButtonY)
				else
					l_hintText_0.Visible = true
					l_hintText_0.Text = "TAP THE SCREEN TO REPAIR"
					v23.Visible = true
					v32 = v23.button.MouseButton1Click:Connect(function()
						if Enum.UserInputState.Begin == Enum.UserInputState.Begin then
							v3:FireServer("removeTurret", v26[1])
						end
					end)
					l_v66_0 = v12.TouchTapInWorld:Connect(function(v82, v83)
						if v16.verifyTap(v82, v83) ~= nil then
							l_v62_0("repairThisTurret", Enum.UserInputState.Begin)
						end
					end)
				end
				l_v67_0 = v1.Button1Up:Connect(function()
					l_v62_0("repairThisTurret", Enum.UserInputState.End)
				end)
				l_v68_0 = l_health_0:GetPropertyChangedSignal("Value"):Connect(function()
					if l_health_0.Value >= 100 then
						v81()
						v81 = nil
					end
				end)
				l_v69_0 = v15:GetInstanceRemovedSignal("turret"):Connect(function(v84)
					if v84 == v26[1] then
						v81()
						v81 = nil
					end
				end)
				l_v70_0 = v6:GetPropertyChangedSignal("Value"):Connect(function()
					if l_Value_0 - v6.Value >= 5 or v6.Value <= 0 then
						v81()
						v81 = nil
					end
					l_Value_0 = v6.Value
				end)
				l_v71_0 = v9.Jumping:Connect(function()
					v81()
					v81 = nil
				end)
				l_v72_0 = v9.Running:Connect(function()
					v81()
					v81 = nil
				end)
			end
		end
	end
	v33 = v15:GetInstanceAddedSignal("turret"):Connect(function(v86)
		local l_health_1 = v86:WaitForChild("settings"):WaitForChild("health")
		local v88 = l_health_1.Value - 10
		local v89 = v21:WaitForChild("repairTag"):Clone()
		local v90 = v21:WaitForChild("bindTag"):Clone()
		local l_Highlight_0 = Instance.new("Highlight")
		local v92 = nil
		local v93 = nil
		v89.Parent = v86
		v90.Parent = v86
		l_Highlight_0.Name = "highlight"
		l_Highlight_0.Enabled = true
		l_Highlight_0.OutlineColor = Color3.fromRGB(255, 0, 0)
		l_Highlight_0.FillTransparency = 1
		l_Highlight_0.Parent = v86
		v17.turret[1].abilityText.Text = v25 - #v15:GetTagged("turret")
		v92 = l_health_1:GetPropertyChangedSignal("Value"):Connect(function()
			v88 = l_health_1.Value - 10
			if v88 < 0 then
				v88 = 0
			end
			l_Highlight_0.OutlineColor = Color3.fromRGB(255 - v88 * 2.55, v88 * 2.55, 0)
			v89.text.TextColor3 = l_Highlight_0.OutlineColor
			if l_health_1.Value < 100 then
				v89.Enabled = true
				v89.text.Text = l_health_1.Value .. "%"
				return
			else
				v89.Enabled = false
				return
			end
		end)
		v93 = v15:GetInstanceRemovedSignal("turret"):Connect(function(v94)
			if v94 == v86 then
				v93:Disconnect()
				v93 = nil
				v92:Disconnect()
				v92 = nil
				v90:Destroy()
				v89:Destroy()
				v17.turret[1].abilityText.Text = v25 - #v15:GetTagged("turret")
			end
		end)
		if #v15:GetTagged("turret") > 0 and v24 == false then
			v24 = true
			local v95 = nil
			do
				local l_v95_0 = v95
				l_v95_0 = v11.RenderStepped:Connect(function()
					if v29 == false and v27 == false and v26[1] == nil then
						if v15:HasTag(v2, "alive") then
							v29 = true
							v26[2] = 8
							for _, v98 in pairs(v15:GetTagged("turret")) do
								local l_base_0 = v98:WaitForChild("base")
								local l_Magnitude_0 = (v10.Position - l_base_0.Position).Magnitude
								if l_Magnitude_0 < v26[2] then
									v26[1] = v98
									v26[2] = l_Magnitude_0
								end
							end
							if v26[1] ~= nil and v35 == nil then
								if v7:GetAttribute("currentActiveDevice") == "computer" then
									v26[1].bindTag.bind.Image = "rbxassetid://" .. v19.requestAsset("bindIcons", "click")
									v26[1].bindTag.bind.Rotation = 0
								elseif v7:GetAttribute("currentActiveDevice") == "xbox" then
									v26[1].bindTag.bind.Image = "rbxassetid://" .. v19.requestAsset("bindIcons", "ButtonY")
									v26[1].bindTag.bind.Rotation = 0
								elseif v7:GetAttribute("currentActiveDevice") == "playstation" then
									v26[1].bindTag.bind.Image = "rbxassetid://" .. v19.requestAsset("bindIcons", "ButtonTriangle")
									v26[1].bindTag.bind.Rotation = 0
								elseif v7:GetAttribute("currentActiveDevice") == "mobile" then
									v26[1].bindTag.bind.Image = "rbxassetid://" .. 4987471241
									v26[1].bindTag.bind.Rotation = 180
								end
								v26[1].bindTag.Enabled = true
								if v7:GetAttribute("currentActiveDevice") == "mobile" then
									v22[1].Visible = true
								end
								v14:BindActionAtPriority("repairTurret", v85, false, 2003, Enum.KeyCode.ButtonY)
								if v7:GetAttribute("currentActiveDevice") == "computer" then
									v34 = v1.Button1Down:Connect(function()
										v85("repairTurret", Enum.UserInputState.Begin)
									end)
								elseif v7:GetAttribute("currentActiveDevice") == "mobile" then
									v34 = v22[2].button.MouseButton1Click:Connect(function()
										v85("repairTurret", Enum.UserInputState.Begin)
									end)
								end
								local v101 = false
								do
									local l_v101_0 = v101
									v36 = v26[1]:GetPropertyChangedSignal("Parent"):Connect(function()
										l_v101_0 = true
									end)
									v35 = v11.RenderStepped:Connect(function()
										if v30 == false then
											v30 = true
											if v26[1] ~= nil then
												local l_base_1 = v26[1]:FindFirstChild("base")
												if l_base_1 ~= nil then
													local l_Magnitude_1 = (v10.Position - l_base_1.Position).Magnitude
													if l_Magnitude_1 > 8 then
														l_v101_0 = true
													elseif v7:GetAttribute("isDowned") == true then
														l_v101_0 = true
													elseif v7:GetAttribute("isDead") == true then
														l_v101_0 = true
													elseif v15:HasTag(v2, "exe") then
														l_v101_0 = true
													end
													if l_v101_0 == false then
														for _, v106 in pairs(v15:GetTagged("turret")) do
															if v106 ~= v26[1] then
																local l_base_2 = v106:WaitForChild("base")
																if (v10.Position - l_base_2.Position).Magnitude < l_Magnitude_1 then
																	l_v101_0 = true
																end
															end
														end
													end
												else
													l_v101_0 = true
												end
											else
												l_v101_0 = true
											end
											if l_v101_0 == true then
												v35:Disconnect()
												v35 = nil
												v36:Disconnect()
												v36 = nil
												if v34 ~= nil then
													v34:Disconnect()
													v34 = nil
												end
												v22[1].Visible = false
												if v26[1] ~= nil then
													local l_bindTag_0 = v26[1]:FindFirstChild("bindTag")
													if l_bindTag_0 ~= nil then
														l_bindTag_0.Enabled = false
													end
												end
												v26[1] = nil
											end
											task.wait(0.05)
											v30 = false
										end
									end)
								end
							end
							task.wait(0.05)
							v29 = false
							return
						elseif v15:HasTag(v2, "dead") then
							l_v95_0:Disconnect()
							l_v95_0 = nil
						end
					end
				end)
			end
		end
	end)
	v37 = v7:GetAttributeChangedSignal("isDead"):Connect(function()
		if v7:GetAttribute("isDead") == true then
			v37:Disconnect()
			v37 = nil
			v33:Disconnect()
			v33 = nil
			v55()
			v14:UnbindAction("repairTurret")
			v14:UnbindAction("repairThisTurret")
			v14:UnbindAction("removeTurret")
		end
	end)
	v38 = v9.Died:Connect(function()
		v55()
		v14:UnbindAction("repairTurret")
		v14:UnbindAction("repairThisTurret")
		v14:UnbindAction("removeTurret")
	end)
end
return v0