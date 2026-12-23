return {
	setPlayerList = function(v0, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12)
		local l_template_0 = v7.list:WaitForChild("template")
		local v14 = v8.requestAsset("characters", "names")
		local v15 = v9.createMobileButton("pingButton", "ping", "pingButton", false, v10, true)
		local l_button_0 = v15.button
		local v17 = nil
		local v18 = nil
		local v19 = nil
		local v20 = nil
		local v21 = nil
		local v22 = {
			good = {
				{
					204, 
					364
				}, 
				Color3.fromRGB(0, 255, 0), 
				100
			}, 
			fine = {
				{
					124, 
					164
				}, 
				Color3.fromRGB(170, 255, 0), 
				200
			}, 
			mid = {
				{
					244, 
					164
				}, 
				Color3.fromRGB(255, 255, 0), 
				250
			}, 
			bad = {
				{
					364, 
					4
				}, 
				Color3.fromRGB(255, 135, 49), 
				300
			}, 
			horrible = {
				{
					764, 
					204
				}, 
				Color3.fromRGB(255, 0, 0), 
				nil
			}
		}
		local function v26(v23, v24)
			if not v23 or not v23:FindFirstChild("ping") then
				return
			end
			local l_ping_0 = v23.ping
			if v24 <= v22.good[3] then
				l_ping_0.TextColor3 = v22.good[2]
				return
			elseif v22.good[3] < v24 and v24 <= v22.fine[3] then
				l_ping_0.TextColor3 = v22.fine[2]
				return
			elseif v22.fine[3] < v24 and v24 <= v22.mid[3] then
				l_ping_0.TextColor3 = v22.mid[2]
				return
			elseif v22.mid[3] < v24 and v24 <= v22.bad[3] then
				l_ping_0.TextColor3 = v22.bad[2]
				return
			else
				if v22.bad[3] < v24 then
					l_ping_0.TextColor3 = v22.horrible[2]
				end
				return
			end
		end
		local function v27(v28)
			if not v28 or not v28.Name then
				return
			end
			local v29 = workspace:WaitForChild(v28.Name, 5)
			if v29 ~= nil then
				local v30 = v2:WaitForChild(v28.Name)
				if not v30 then
					return
				end
				local v31 = l_template_0:Clone()
				local l_ping_1 = v28:WaitForChild("ping")
				local _ = v28:WaitForChild("device")
				local _ = v28:WaitForChild("character")
				local l_adminSettings_0 = v28:FindFirstChild("adminSettings")
				local v36 = nil
				local v37 = nil
				local v38 = nil
				local v39 = nil
				local v40 = nil
				local v41 = nil
				v31.Name = v28.Name
				if v31:FindFirstChild("username") then
					v31.username.Text = v28.Name
				end
				if v31:FindFirstChild("ping") and l_ping_1 then
					v31.ping.Text = l_ping_1.Value .. " ms"
				end
				v31.Visible = true
				if v31:FindFirstChild("character") and v30 and v30.UserId then
					v31.character.Image = "https://www.roblox.com/headshot-thumbnail/image?userId=" .. v30.UserId .. "&width=420&height=420&format=png"
				end
				if l_adminSettings_0 ~= nil then
					local l_fakeUsername_0 = l_adminSettings_0:WaitForChild("fakeUsername")
					if l_fakeUsername_0.Value ~= "" and v31:FindFirstChild("username") then
						v31.username.Text = l_fakeUsername_0.Value
					end
					v40 = l_fakeUsername_0:GetPropertyChangedSignal("Value"):Connect(function()
						if #v4:GetTagged("blackout") <= 0 and v31:FindFirstChild("username") then
							if l_fakeUsername_0.Value ~= "" then
								v31.username.Text = l_fakeUsername_0.Value
								return
							else
								v31.username.Text = v28.Name
							end
						end
					end)
				end
				if v28.Name == v0.Name and v31:FindFirstChild("background") then
					v31.background.ImageColor3 = Color3.fromRGB(150, 0, 0)
				end
				v31.Parent = v7.list
				if v28.Name == v0.Name and v31:FindFirstChild("background") then
					v31.background.ImageColor3 = Color3.fromRGB(170, 0, 0)
				end
				if v14 then
					for _, v44 in pairs(v14) do
						if v4:HasTag(v29, v44) then
							v36 = v44
							local characterIcon = v8.requestAsset("characterIcons", v44, 1)
							local iconSize = v8.requestAsset("playerListIconStats", v44, 1)
							local iconPosition = v8.requestAsset("playerListIconStats", v44, 2)
							if characterIcon and v31:FindFirstChild("character") then
								v31.character.Image = "rbxassetid://" .. characterIcon
							end
							if iconSize and v31:FindFirstChild("character") then
								v31.character.Size = iconSize
							end
							if iconPosition and v31:FindFirstChild("character") then
								v31.character.Position = iconPosition
							end
							v31.Parent = v7.ingameList
						else
							local v45 = nil
							local v46 = nil
							do
								local l_v45_0, l_v46_0 = v45, v46
								l_v45_0 = v4:GetInstanceAddedSignal(v44):Connect(function(v49)
									if v49 == v29 then
										l_v45_0:Disconnect()
										l_v45_0 = nil
										v36 = v44
										
										local _, characterIcon = pcall(function()
											return v8.requestAsset("characterIcons", v36, 1)
										end)
										
										local _, iconSize = pcall(function() 
											return v8.requestAsset("playerListIconStats", v44, 1)
										end)
										
										local _, iconPosition = pcall(function() 
											return v8.requestAsset("playerListIconStats", v44, 2)
										end)
										
										if characterIcon and v31:FindFirstChild("character") then
											v31.character.Image = "rbxassetid://" .. characterIcon
										end
										
										if iconSize and v31:FindFirstChild("character") then
											v31.character.Size = iconSize
										end
										
										if iconPosition and v31:FindFirstChild("character") then
											v31.character.Position = iconPosition
										end
										
										v31.Parent = v7.ingameList
									end
								end)
								l_v46_0 = v4:GetInstanceAddedSignal("exe"):Connect(function(v50)
									if v50 == v29 then
										l_v46_0:Disconnect()
										l_v46_0 = nil
										if v36 ~= nil then
											local exeIcon = v8.requestAsset("characterIcons", v36, 2)
											if exeIcon and v31:FindFirstChild("character") then
												v31.character.Image = "rbxassetid://" .. exeIcon
											end
										end
									end
								end)
							end
						end
					end
				end
				v26(v31, l_ping_1.Value)
				v37 = l_ping_1:GetPropertyChangedSignal("Value"):Connect(function()
					v26(v31, l_ping_1.Value)
					if v31:FindFirstChild("ping") then
						v31.ping.Text = l_ping_1.Value .. " ms"
					end
				end)
				v38 = v4:GetInstanceAddedSignal("blackout"):Connect(function(_)
					if v28.Name ~= v0.Name then
						if v31 and v31:FindFirstChild("character")  then
							v31.character.ImageColor3 = Color3.fromRGB(0, 0, 0)
						end

						if v31 and v31:FindFirstChild("username")  then
							v31.username.Text = "???"
						end
					end
					local v52 = nil
					v52 = v4:GetInstanceRemovedSignal("blackout"):Connect(function(_)
						v52:Disconnect()
						v52 = nil
						if v31 and v31:FindFirstChild("character") then
							v31.character.ImageColor3 = Color3.fromRGB(255, 255, 255)
						end
						if v31 and v31:FindFirstChild("username") then
							v31.username.Text = v28.Name
						end
					end)
				end)
				v39 = v29:GetPropertyChangedSignal("Parent"):Connect(function()
					if v29.Parent == nil then
						if v39 then
							v39:Disconnect()
							v39 = nil
						end
						if v41 then
							v41:Disconnect()
							v41 = nil
						end
						if v37 then
							v37:Disconnect()
							v37 = nil
						end
						if v40 ~= nil then
							v40:Disconnect()
							v40 = nil
						end
						if v31 then
							v31:Destroy()
						end
						v27(v28)
					end
				end)
				v41 = v28.Destroying:Connect(function()
					if v39 then
						v39:Disconnect()
						v39 = nil
					end
					if v41 then
						v41:Disconnect()
						v41 = nil
					end
					if v37 then
						v37:Disconnect()
						v37 = nil
					end
					if v40 ~= nil then
						v40:Disconnect()
						v40 = nil
					end
					if v31 then
						v31:Destroy()
					end
				end)
				return
			else
				return
			end
		end
		local function v56(v54, v55)
			if v54 == "menu" and v55 == Enum.UserInputState.Begin and v12.Visible == false then
				if v7.Visible == false then
					v7.Visible = true
					return
				else
					v7.Visible = false
				end
			end
		end
		for _, v58 in pairs(v6:GetChildren()) do
			v27(v58)
		end
		if v3.TouchEnabled then
			v15.Visible = true
		end
		v5:BindActionAtPriority("menu", v56, false, 2002, Enum.KeyCode.Tab, Enum.KeyCode.DPadUp)
		v17 = v6.ChildAdded:Connect(function(v59)
			v27(v59)
		end)
		v18 = l_button_0.MouseButton1Click:Connect(function()
			if Enum.UserInputState.Begin == Enum.UserInputState.Begin and v12.Visible == false then
				if v7.Visible == false then
					v7.Visible = true
					return
				else
					v7.Visible = false
				end
			end
		end)
		v19 = v4:GetInstanceAddedSignal("morphed"):Connect(function(v60)
			if v60 == v1 then
				v7.list.Visible = false
				v7.ingameList.Visible = true
				local v61 = nil
				do
					local l_v61_0 = v61
					l_v61_0 = v4:GetInstanceRemovedSignal("morphed"):Connect(function(v63)
						if v63 == v1 then
							v7.list.Visible = true
							v7.ingameList.Visible = false
							l_v61_0:Disconnect()
							l_v61_0 = nil
						end
					end)
				end
			end
		end)
		v20 = v11:GetPropertyChangedSignal("Visible"):Connect(function()
			if v11.Visible == true then
				v7.list.Visible = false
				v7.ingameList.Visible = true
				return
			else
				if not v4:HasTag(v1, "morphed") then
					v7.list.Visible = true
					v7.ingameList.Visible = false
				end
				return
			end
		end)
		v21 = v12:GetPropertyChangedSignal("Visible"):Connect(function()
			if v12.Visible == true then
				v7.Visible = false
			end
		end)
	end
}