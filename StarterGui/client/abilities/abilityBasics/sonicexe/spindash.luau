-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local v0 = {}
v0.setSpindash = function(v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, _, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22) --[[ Line: 3 ]] --[[ Name: setSpindash ]]
	-- upvalues: v0 (copy)
	local v23 = 0
	local v24 = 20
	local v25 = {}
	local v26 = false
	local v27 = 1
	local v28 = false
	local v29 = false
	local l_actionText_0 = v22:WaitForChild("actionText")
	local l_secondActionText_0 = v22:WaitForChild("secondActionText")
	local l_bar_0 = v22:WaitForChild("bar")
	local l_bind_0 = l_actionText_0.bind
	local l_bind_1 = l_secondActionText_0.bind
	local l_bind_2 = l_bar_0.bind
	local l_stains_0 = l_bar_0.stains
	local l_charge_0 = l_bar_0.bar.charge
	local l_mobileTip_0 = l_bar_0.mobileTip
	local _ = l_bind_2.Size
	local _ = l_bind_2.Position
	local l_spindashHitbox_0 = v4.torso.spindashHitbox
	local v42 = nil
	local v43 = TweenInfo.new(0.06, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
	local v44 = TweenInfo.new(0.05, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, true, 0)
	local v45 = nil
	local v46 = v10:Create(l_bind_2, v44, {
		Position = UDim2.new(0.176, 0, -0.254, 0), 
		Size = UDim2.new(0.645, 0, 1.419, 0)
	})
	local v47 = nil
	local v48 = nil
	local v49 = nil
	local v50 = nil
	local v51 = nil
	v0.spindash = function(v52) --[[ Line: 85 ]] --[[ Name: spindash ]]
		-- upvalues: v17 (copy), v19 (copy), v2 (copy), v3 (copy), v9 (copy), v0 (ref), v20 (copy)
		if v52 == Enum.UserInputState.Begin and v17.checkForCooldowns(v19, "sonicExeSpindashCooldown") == false and v2.FloorMaterial ~= Enum.Material.Air and v3:FindFirstChild("knockback") == nil and v9.invisibility[1]:GetAttribute("active") == false and v9.attack[1]:GetAttribute("active") == false then
			v0.callSpindash()
			v17.secureLocalCooldowns(v19, "sonicExeSpindashCooldown")
			v20:FireServer("spindash")
		end
	end
	local function v55(v53, v54) --[[ Line: 108 ]] --[[ Name: cancelSpindashBind ]]
		-- upvalues: v0 (ref)
		if v53 == "cancelSpindash" and v54 == Enum.UserInputState.Begin then
			v0.cancelSpindash()
		end
	end
	v0.callSpindash = function() --[[ Line: 118 ]] --[[ Name: callSpindash ]]
		-- upvalues: v1 (copy), v14 (copy), v27 (ref), v15 (copy), v26 (ref), v3 (copy), l_charge_0 (copy), v24 (ref), v9 (copy), l_bar_0 (copy), v42 (ref), v6 (copy), l_mobileTip_0 (copy), v47 (ref), v0 (ref), v49 (ref), l_actionText_0 (copy), l_secondActionText_0 (copy), l_bind_2 (copy), l_stains_0 (copy), v5 (copy), l_bind_0 (copy), l_bind_1 (copy), v8 (copy), v13 (copy), v20 (copy), v55 (copy), v48 (ref), v23 (ref), v12 (copy), l_spindashHitbox_0 (copy), v25 (copy), v18 (copy), v21 (copy), v28 (ref), v29 (ref), v7 (copy)
		local v56 = RaycastParams.new()
		v56.FilterType = Enum.RaycastFilterType.Exclude
		v56.FilterDescendantsInstances = {
			v1, 
			v14:GetTagged("morphed"), 
			v14:GetTagged("turret")
		}
		v27 = 1
		v15:SetAttribute("muteFootstepSounds", true)
		v26 = false
		v15:SetAttribute("canMove", false)
		v15:SetAttribute("canJump", false)
		for _, v58 in pairs(v3:GetChildren()) do
			if v58.ClassName == "LinearVelocity" then
				v58.Enabled = false
			end
		end
		l_charge_0.Position = UDim2.new(-(-(v24 / 130) + 1), 0, 0, 0)
		v9.spindash[1]:SetAttribute("active", true)
		l_bar_0.Visible = true
		if v15:GetAttribute("currentActiveDevice") == "mobile" then
			v42 = v6.getJumpButton()
			if v42 ~= nil then
				v42.Visible = true
				v42.icon.ImageColor3 = Color3.fromRGB(0, 255, 0)
				l_mobileTip_0.Visible = true
				l_mobileTip_0.Text = "TAP THE JUMP BUTTON TO CHARGE!"
				v47 = v42.MouseButton1Click:Connect(function() --[[ Line: 181 ]]
					-- upvalues: v0 (ref)
					v0.chargeSpindash("chargeSpindash", Enum.UserInputState.Begin)
				end)
				v49 = v42:GetPropertyChangedSignal("Visible"):Connect(function() --[[ Line: 188 ]]
					-- upvalues: v42 (ref)
					if v42.Visible == false then
						v42.Visible = true
					end
				end)
			end
		elseif v15:GetAttribute("currentActiveDevice") == "computer" then
			l_actionText_0.Visible = true
			l_actionText_0.Text = "SWITCH"
			l_secondActionText_0.Text = "CANCEL"
			l_bind_2.Visible = true
			l_stains_0.Visible = true
			l_bind_2.Image = "rbxassetid://" .. v5.requestAsset("bindIcons", "space")
			l_bind_0.Image = "rbxassetid://" .. v5.requestAsset("bindIcons", "R")
			l_bind_1.Image = "rbxassetid://" .. v5.requestAsset("bindIcons", "Q")
		elseif v15:GetAttribute("currentActiveDevice") == "xbox" or v15:GetAttribute("currentActiveDevice") == "playstation" then
			l_actionText_0.Visible = true
			l_actionText_0.Text = "SWITCH"
			l_secondActionText_0.Text = "CANCEL"
			l_bind_2.Visible = true
			l_stains_0.Visible = true
			if v15:GetAttribute("currentActiveDevice") == "xbox" then
				l_bind_2.Image = "rbxassetid://" .. v5.requestAsset("bindIcons", "ButtonA")
				l_bind_0.Image = "rbxassetid://" .. v5.requestAsset("bindIcons", "ButtonB")
				l_bind_1.Image = "rbxassetid://" .. v5.requestAsset("bindIcons", "ButtonX")
			elseif v15:GetAttribute("currentActiveDevice") == "playstation" then
				l_bind_2.Image = "rbxassetid://" .. v5.requestAsset("bindIcons", "ButtonCross")
				l_bind_0.Image = "rbxassetid://" .. v5.requestAsset("bindIcons", "ButtonCircle")
				l_bind_1.Image = "rbxassetid://" .. v5.requestAsset("bindIcons", "ButtonSquare")
			end
		end
		v8.spindash:Play(0.2, nil, 1.3)
		v13:BindActionAtPriority("chargeSpindash", v0.chargeSpindash, false, 2002, Enum.KeyCode.Space, Enum.KeyCode.ButtonA)
		v13:BindActionAtPriority("cameraType", v0.setCameraType, false, 2002, Enum.KeyCode.R, Enum.KeyCode.ButtonB)
		v20:FireServer("playSpindashSound", "spindash")
		task.delay(1.5, function() --[[ Line: 271 ]]
			-- upvalues: v26 (ref), v42 (ref), v6 (ref), v49 (ref), l_bar_0 (ref), v15 (ref), v20 (ref), v13 (ref), v55 (ref), l_secondActionText_0 (ref), v9 (ref), v48 (ref), v0 (ref), v23 (ref), v3 (ref), v24 (ref), v12 (ref), l_spindashHitbox_0 (ref), v1 (ref), v14 (ref), v25 (ref), v18 (ref), v21 (ref), v28 (ref), v8 (ref), v29 (ref), v56 (copy), v7 (ref)
			if v26 == false then
				local l_LinearVelocity_0 = Instance.new("LinearVelocity")
				v42 = v6.getJumpButton()
				local v60 = nil
				local v61 = nil
				local v62 = nil
				local v63 = nil
				local v64 = nil
				if v49 ~= nil then
					v49:Disconnect()
					v49 = nil
				end
				if v42 ~= nil then
					v42.Visible = false
				end
				l_bar_0.Visible = false
				v15:SetAttribute("canMove", true)
				v20:FireServer("playSpindashSound", "spindashDrop")
				v13:BindActionAtPriority("cancelSpindash", v55, false, 2005, Enum.KeyCode.Q, Enum.KeyCode.ButtonX)
				if v15:GetAttribute("currentActiveDevice") == "computer" then
					l_secondActionText_0.Visible = true
				elseif v15:GetAttribute("currentActiveDevice") == "xbox" or v15:GetAttribute("currentActiveDevice") == "playstation" then
					l_secondActionText_0.Visible = true
				else
					v9.spindash[2].button.message.Text = "CANCEL"
					v48 = v9.spindash[2].button.MouseButton1Click:Connect(function() --[[ Line: 336 ]]
						-- upvalues: v0 (ref)
						v0.cancelSpindash()
					end)
				end
				v13:UnbindAction("chargeSpindash")
				v23 = 0
				l_LinearVelocity_0.Name = "spindashBoost"
				l_LinearVelocity_0.Attachment0 = v3:FindFirstChildOfClass("Attachment")
				l_LinearVelocity_0.ForceLimitMode = Enum.ForceLimitMode.PerAxis
				l_LinearVelocity_0.MaxAxesForce = Vector3.new(20000, 0, 20000, 0)
				l_LinearVelocity_0.Parent = v3
				l_LinearVelocity_0.VectorVelocity = v3.CFrame.LookVector * v24
				v60 = v12.RenderStepped:Connect(function() --[[ Line: 363 ]]
					-- upvalues: l_spindashHitbox_0 (ref), v1 (ref), v14 (ref), v25 (ref), v18 (ref), v21 (ref)
					local l_workspace_PartsInPart_0 = workspace:GetPartsInPart(l_spindashHitbox_0)
					for _, v67 in pairs(l_workspace_PartsInPart_0) do
						if v1:IsAncestorOf(v67) == false and v67.Parent.Parent then
							local l_Parent_0 = v67.Parent.Parent
							if (v67.Name == "collision" or v67.Name == "blockHitbox" and v14:HasTag(l_Parent_0, "blocking")) and (v14:HasTag(l_Parent_0, "alive") and not v14:HasTag(l_Parent_0, "iframes") or v14:HasTag(l_Parent_0, "turret")) and table.find(v25, l_Parent_0) == nil then
								table.insert(v25, l_Parent_0)
								task.delay(0.6, function() --[[ Line: 396 ]]
									-- upvalues: v25 (ref), l_Parent_0 (copy)
									for v69, v70 in pairs(v25) do
										if v70 == l_Parent_0 then
											table.remove(v25, v69)
										end
									end
								end)
								v18.shakeScreen(6, 5, 15)
								v21:FireServer(l_Parent_0)
							end
						end
					end
				end)
				v61 = v12.RenderStepped:Connect(function() --[[ Line: 423 ]]
					-- upvalues: v28 (ref), v24 (ref), v15 (ref), v8 (ref)
					if v28 == false then
						v28 = true
						v24 = v24 * 0.97
						local v71 = v15:GetAttribute("currentSpeed") / 40
						v8.spindash:AdjustSpeed(v71)
						task.wait(0.2)
						v28 = false
					end
				end)
				do
					local l_v60_0, l_v61_0, l_v62_0, l_v63_0, l_v64_0 = v60, v61, v62, v63, v64
					l_v62_0 = l_LinearVelocity_0.Destroying:Connect(function() --[[ Line: 447 ]]
						-- upvalues: l_v62_0 (ref), l_v60_0 (ref), l_v61_0 (ref), l_v63_0 (ref), l_v64_0 (ref), v8 (ref), v24 (ref), v0 (ref), v25 (ref)
						l_v62_0:Disconnect()
						l_v62_0 = nil
						l_v60_0:Disconnect()
						l_v60_0 = nil
						l_v61_0:Disconnect()
						l_v61_0 = nil
						l_v63_0:Disconnect()
						l_v63_0 = nil
						l_v64_0:Disconnect()
						l_v64_0 = nil
						v8.spindash:Stop(0.2)
						v24 = 20
						v0.cancelSpindash()
						table.clear(v25)
					end)
					l_v63_0 = v12.RenderStepped:Connect(function() --[[ Line: 488 ]]
						-- upvalues: l_LinearVelocity_0 (copy), v3 (ref), v24 (ref)
						l_LinearVelocity_0.VectorVelocity = v3.CFrame.LookVector * v24
					end)
					l_v64_0 = v12.RenderStepped:Connect(function() --[[ Line: 495 ]]
						-- upvalues: v29 (ref), v3 (ref), v56 (ref), v20 (ref), v12 (ref), v7 (ref)
						if v29 == false then
							v29 = true
							local v77 = workspace:Raycast(v3.Position, v3.CFrame.LookVector * 1.5, v56)
							if v77 ~= nil and v77.Instance.Transparency ~= 1 and v3:FindFirstChild("spindashKnockback") == nil then
								local l_LinearVelocity_1 = Instance.new("LinearVelocity")
								local v79 = nil
								local v80 = nil
								if v3:FindFirstChild("spindashBoost") then
									local l_spindashBoost_0 = v3.spindashBoost
									l_spindashBoost_0.Enabled = false
									task.delay(0.3, function() --[[ Line: 529 ]]
										-- upvalues: l_spindashBoost_0 (copy)
										l_spindashBoost_0.Enabled = true
									end)
								end
								v20:FireServer("playSpindashSound", "spindashCollision")
								l_LinearVelocity_1.Name = "spindashKnockback"
								l_LinearVelocity_1.Attachment0 = v3:FindFirstChildOfClass("Attachment")
								l_LinearVelocity_1.ForceLimitMode = Enum.ForceLimitMode.PerAxis
								l_LinearVelocity_1.MaxAxesForce = Vector3.new(20000, 0, 20000, 0)
								l_LinearVelocity_1.Parent = v3
								l_LinearVelocity_1.VectorVelocity = -v3.CFrame.LookVector * 90
								v79 = v12.RenderStepped:Connect(function() --[[ Line: 553 ]]
									-- upvalues: l_LinearVelocity_1 (copy), v3 (ref)
									l_LinearVelocity_1.VectorVelocity = -v3.CFrame.LookVector * 90
								end)
								do
									local l_v79_0, l_v80_0 = v79, v80
									l_v80_0 = l_LinearVelocity_1.Destroying:Connect(function() --[[ Line: 560 ]]
										-- upvalues: l_v80_0 (ref), l_v79_0 (ref)
										l_v80_0:Disconnect()
										l_v80_0 = nil
										l_v79_0:Disconnect()
										l_v79_0 = nil
									end)
									v7:AddItem(l_LinearVelocity_1, 0.2)
								end
							end
							task.wait(0.05)
							v29 = false
						end
					end)
					v7:AddItem(l_LinearVelocity_0, 4)
				end
			end
		end)
	end
	v0.cancelSpindash = function(wasKnocked) --[[ Line: 593 ]] --[[ Name: cancelSpindash ]]
		-- upvalues: v3 (copy), l_actionText_0 (copy), l_secondActionText_0 (copy), l_mobileTip_0 (copy), v9 (copy), v15 (copy), v42 (ref), v6 (copy), v13 (copy), v26 (ref), v8 (copy), v16 (copy), v20 (copy), v47 (ref), v48 (ref), v49 (ref), l_bar_0 (copy), l_bind_2 (copy), l_stains_0 (copy)
		for _, v85 in pairs(v3:GetChildren()) do
			if v85.ClassName == "LinearVelocity" then
				v85.Enabled = true
			end
		end
		l_actionText_0.Visible = false
		l_secondActionText_0.Visible = false
		l_mobileTip_0.Visible = false
		v9.spindash[2].button.message.Text = ""
		v15:SetAttribute("muteFootstepSounds", false)
		v42 = v6.getJumpButton()
		if v42 ~= nil then
			v42.icon.ImageColor3 = Color3.fromRGB(255, 255, 255)
		end
		v9.spindash[1]:SetAttribute("active", false)
		v15:SetAttribute("canMove", true)
		v15:SetAttribute("canJump", true)
		v13:UnbindAction("cancelSpindash")
		v13:UnbindAction("chargeSpindash")
		v13:UnbindAction("cameraType")
		v26 = true
		v8.spindash:Stop(0.2)
		v16.deactivateShiftLock()
		if v3:FindFirstChild("spindashBoost") then
			v3.spindashBoost:Destroy()
		end
		if not wasKnocked then
			v20:FireServer("cancelSpindash")
		end
		if v47 ~= nil then
			v47:Disconnect()
			v47 = nil
		end
		if v48 ~= nil then
			v48:Disconnect()
			v48 = nil
		end
		if v49 ~= nil then
			v49:Disconnect()
			v49 = nil
		end
		l_bar_0.Visible = false
		l_bind_2.Visible = false
		l_stains_0.Visible = false
	end
	v0.setCameraType = function(v86, v87) --[[ Line: 698 ]] --[[ Name: setCameraType ]]
		-- upvalues: v27 (ref), v16 (copy)
		if v86 == "cameraType" and v87 == Enum.UserInputState.Begin then
			if v27 == 1 then
				v16.activateShiftLock()
				v27 = v27 + 1
				return
			else
				v27 = 1
				v16.deactivateShiftLock()
			end
		end
	end
	v0.chargeSpindash = function(v88, v89) --[[ Line: 719 ]] --[[ Name: chargeSpindash ]]
		-- upvalues: v46 (copy), v24 (ref), v45 (ref), v10 (copy), l_charge_0 (copy), v43 (copy), v23 (ref), v20 (copy)
		if v88 == "chargeSpindash" and v89 == Enum.UserInputState.Begin then
			v46:Play()
			if v24 + 12 < 130 then
				v24 = v24 + 12
			else
				v24 = 130
			end
			v45 = v10:Create(l_charge_0, v43, {
				Position = UDim2.new(-(-(v24 / 130) + 1), 0, 0, 0)
			})
			v45:Play()
			v23 = v23 + 1
			v20:FireServer("playSpindashSound", "spindash")
		end
	end
	v50 = v3.ChildAdded:Connect(function(v90) --[[ Line: 750 ]]
		-- upvalues: v0 (ref)
		if v90.Name == "knockback" then
			v0.cancelSpindash(true)
		end
	end)
	v51 = v2.Died:Connect(function() --[[ Line: 760 ]]
		-- upvalues: v0 (ref)
		v0.cancelSpindash()
	end)
end
return v0