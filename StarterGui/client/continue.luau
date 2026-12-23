-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local v0 = {}
v0.setContinueScreenStuff = function(v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, _, v19) --[[ Line: 3 ]] --[[ Name: setContinueScreenStuff ]]
	-- upvalues: v0 (copy)
	local v20 = require(v11.shortcuts)
	local l_screen_0 = v3:WaitForChild("screen")
	local l_static_0 = l_screen_0.static
	local l_introStatic_0 = l_screen_0.introStatic
	local l_parallax_0 = l_screen_0.parallax
	local l_button_0 = l_screen_0.button
	local l_text_0 = l_button_0.text
	local l_timer_0 = l_screen_0.timer
	local l_title_0 = l_screen_0.title
	local l_hands_0 = l_screen_0.hands
	local l_Position_0 = l_timer_0.Position
	local _ = l_hands_0.rightPos.Position
	local _ = l_hands_0.leftPos.Position
	local v33 = TweenInfo.new(3, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false)
	local v34 = TweenInfo.new(15, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
	local v35 = TweenInfo.new(0.1, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
	local v36 = TweenInfo.new(0.7, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
	local v37 = TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false, 0)
	local v38 = TweenInfo.new(3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false, 0)
	local v39 = v8:Create(l_introStatic_0, v37, {
		BackgroundTransparency = 1, 
		ImageTransparency = 1
	})
	local v40 = nil
	local v41 = nil
	local v42 = v8:Create(l_hands_0.rightPos, v34, {
		Position = UDim2.new(0.6, 0, 0.226, 0)
	})
	local v43 = v8:Create(l_hands_0.leftPos, v34, {
		Position = UDim2.new(0.15, 0, 0.192, 0)
	})
	local v44 = v8:Create(v14.death, v33, {
		Volume = 4
	})
	local v45 = v8:Create(l_parallax_0, v34, {
		Position = UDim2.new(-1, 0, 0, 0)
	})
	local v46 = false
	local v47 = false
	local v48 = 10
	local v49 = 0
	local v50 = 25
	local v51 = 1
	local v52 = 1
	local v53 = false
	local v54 = false
	local v55 = false
	local v56 = nil
	local v57 = nil
	local v58 = nil
	local v59 = {
		4388380516, 
		4388381112, 
		4388381606, 
		4388382104, 
		4388382493, 
		4388382958, 
		4388383410, 
		4388383891
	}
	local v60 = {
		{
			236543215, 
			0
		}, 
		{
			236543215, 
			180
		}, 
		{
			236777652, 
			0
		}, 
		{
			236777652, 
			180
		}
	}
	local v61 = {
		1.1, 
		1.2, 
		2.5, 
		2.6, 
		3.6, 
		3.7, 
		4.8, 
		4.9, 
		6, 
		6.1, 
		6.6, 
		6.7, 
		7.2, 
		7.3, 
		7.8, 
		7.9, 
		8.4, 
		8.5, 
		9, 
		9.1, 
		9.6, 
		9.7
	}

	v0.skipToSpectate = function()
		if v13.Value == false and v19.Value ~= "doubleTrouble" then
			v14.death.Volume = 0.5
			v44:Play()
			v14.death:Play()
			task.delay(4, function() 
				if v13.Value == false then
					v14.death:Stop()
					local currentMapName = v17.findCurrentMap()
					v17.requestEnviroment(currentMapName, "bypass")
					task.delay(2, function() 
						v12.Visible = true
						v3.Visible = false
					end)
				end
			end)
		else
			if v19.Value == "doubleTrouble" then
				task.delay(3, function() 
					v12.Visible = true
				end)
			end
		end
	end

	v0.callContinueScreen = function() --[[ Line: 157 ]] --[[ Name: callContinueScreen ]]
		-- upvalues: v13 (copy), v19 (copy), v14 (copy), v44 (copy), v3 (copy), l_screen_0 (copy), v39 (copy), v9 (copy), l_text_0 (copy), v17 (copy), v16 (copy), v6 (copy), v1 (copy), v15 (copy), v0 (ref), v5 (copy), v10 (copy), v20 (copy), v7 (copy), v55 (ref), v4 (copy), v61 (copy), v49 (ref), l_parallax_0 (copy), v8 (copy), v36 (copy), v38 (copy), v54 (ref), l_button_0 (copy), v45 (copy), v53 (ref), v51 (ref), v59 (copy), v52 (ref), v60 (copy), l_hands_0 (copy), v40 (ref), v35 (copy), v41 (ref), l_introStatic_0 (copy), l_static_0 (copy), v46 (ref), v50 (ref), l_timer_0 (copy), l_title_0 (copy), v48 (ref), l_Position_0 (copy), v47 (ref), v12 (copy), v42 (copy), v43 (copy)

		v50 = 25
		v46 = false
		v47 = false
		v48 = 10
		v49 = 0

		if v13.Value == false and v19.Value ~= "doubleTrouble" then
			v14.death.Volume = 0.5
			v44:Play()
			v14.death:Play()
			task.delay(4, function() --[[ Line: 172 ]]
				-- upvalues: v13 (ref), v3 (ref), v14 (ref), l_screen_0 (ref), v39 (ref), v9 (ref), l_text_0 (ref), v17 (ref), v16 (ref), v6 (ref), v1 (ref), v15 (ref), v0 (ref), v5 (ref), v10 (ref), v20 (ref), v7 (ref), v55 (ref), v4 (ref), v61 (ref), v49 (ref), l_parallax_0 (ref), v8 (ref), v36 (ref), v38 (ref), v54 (ref), l_button_0 (ref), v45 (ref), v53 (ref), v51 (ref), v59 (ref), v52 (ref), v60 (ref), l_hands_0 (ref), v40 (ref), v35 (ref), v41 (ref), l_introStatic_0 (ref), l_static_0 (ref), v46 (ref), v50 (ref), l_timer_0 (ref), l_title_0 (ref), v48 (ref), l_Position_0 (ref), v47 (ref), v12 (ref), v42 (ref), v43 (ref)
				if v13.Value == false then
					v3.Visible = true
					v14.death:Stop()
					task.delay(5, function() --[[ Line: 184 ]]
						-- upvalues: v13 (ref), l_screen_0 (ref), v39 (ref), v9 (ref), l_text_0 (ref), v17 (ref), v16 (ref), v6 (ref), v1 (ref), v15 (ref), v0 (ref), v5 (ref), v10 (ref), v3 (ref), v20 (ref), v7 (ref), v55 (ref), v4 (ref), v61 (ref), v49 (ref), l_parallax_0 (ref), v8 (ref), v36 (ref), v38 (ref), v54 (ref), l_button_0 (ref), v45 (ref), v53 (ref), v51 (ref), v59 (ref), v52 (ref), v60 (ref), l_hands_0 (ref), v40 (ref), v35 (ref), v41 (ref), l_introStatic_0 (ref), l_static_0 (ref), v46 (ref), v50 (ref), l_timer_0 (ref), l_title_0 (ref), v14 (ref), v48 (ref), l_Position_0 (ref), v47 (ref), v12 (ref), v42 (ref), v43 (ref)
						if v13.Value == false then
							l_screen_0.Visible = true
							task.delay(1.3, function() --[[ Line: 193 ]]
								-- upvalues: v39 (ref)
								v39:Play()
							end)
							if v9:GetAttribute("currentActiveDevice") == "mobile" then
								l_text_0.Text = "TAP TO CONTINUE"
							elseif v9:GetAttribute("currentActiveDevice") == "xbox" then
								l_text_0.Text = "PRESS BUTTON A TO CONTINUE"
							elseif v9:GetAttribute("currentActiveDevice") == "playstation" then
								l_text_0.Text = "PRESS CROSS BUTTON TO CONTINUE"
							elseif v9:GetAttribute("currentActiveDevice") == "computer" then
								l_text_0.Text = "PRESS SPACE TO CONTINUE"
							end
							v17.forceSoundtrack("continue")
							local v62 = nil
							local v63 = "sonicexe"
							local v64 = v16.requestAsset("characters", "names")
							for _, v66 in pairs(v64) do
								if v6:HasTag(v1, v66) then
									v62 = v66
								end
							end
							if #v6:GetTagged("kolossos") > 0 then
								v63 = "kolossos"
							elseif #v6:GetTagged("tailsdoll") > 0 then
								v63 = "tailsdoll"
							end
							local v67 = v15[v62 .. "exe"]:Clone()
							local v68 = v15[v63]:Clone()
							local l_controller_0 = v67:WaitForChild("controller")
							local l_controller_1 = v68:WaitForChild("controller")
							v67.Parent = l_screen_0.player.simulation
							v68.Parent = l_screen_0.exe.simulation
							local v71 = v16.createAnimation(v16.requestAsset("animations", v62, "idle", 1), l_controller_0)
							local v72 = v16.createAnimation(v16.requestAsset("animations", v63, "idle", 1), l_controller_1)
							v71:Play()
							v72:Play()
							local v73 = nil
							local v74 = nil
							local v75 = nil
							local v76 = nil
							local v77 = nil
							local v78 = nil
							local v79 = nil
							local v80 = nil
							local v81 = nil
							do
								local l_v73_0, l_v74_0, l_v75_0, l_v76_0, l_v77_0, l_v78_0, l_v79_0, l_v80_0, l_v81_0 = v73, v74, v75, v76, v77, v78, v79, v80, v81
								v0.continued = function(v91, v92) --[[ Line: 296 ]]
									-- upvalues: v5 (ref), v0 (ref), l_v79_0 (ref), l_v80_0 (ref), l_v74_0 (ref), v10 (ref), v3 (ref), v6 (ref), v1 (ref), v9 (ref), v20 (ref)
									if v91 == "continued" and v92 == Enum.UserInputState.Begin then
										v5:UnbindAction("continued")
										v0.continued = nil
										l_v79_0:Disconnect()
										l_v79_0 = nil
										l_v80_0:Disconnect()
										l_v80_0 = nil
										l_v74_0:Disconnect()
										l_v74_0 = nil
										v10:FireServer("Restore") -- MANDAMOS RESTORE AL SERVER
										v3.Visible = false

										-- [ARREGLO DE SINCRONIZACIÓN Y EXPRESIÓN DE AMY]
										-- Eliminamos el isDead instantáneo de aquí. No hacemos nada localmente.
										-- Esperamos a que el servidor termine la animación del corazón y mande "WakeUp".
										if not v1:GetAttribute("IsAmyPrime") then
											local v93 = nil
											do
												local l_v93_0 = v93
												l_v93_0 = v6:GetInstanceAddedSignal("exe"):Connect(function(v95) --[[ Line: 331 ]]
													-- upvalues: v1 (ref), l_v93_0 (ref), v9 (ref), v20 (ref)
													if v95 == v1 then
														l_v93_0:Disconnect()
														l_v93_0 = nil
														v9:SetAttribute("isDead", false)
														v20.setDefaultOffset()
													end
												end)
											end
										end
									end
								end
								v5:BindActionAtPriority("continued", v0.continued, false, 2002, Enum.KeyCode.Space, Enum.KeyCode.ButtonA)
								l_v73_0 = v7.RenderStepped:Connect(function() --[[ Line: 354 ]]
									-- upvalues: v55 (ref), v4 (ref), v61 (ref), v49 (ref), l_screen_0 (ref), l_parallax_0 (ref), v8 (ref), v36 (ref), v38 (ref)
									if v55 == false then
										v55 = true
										local v96 = math.round(v4.TimePosition * 10) / 10
										for _, v98 in pairs(v61) do
											if v96 == v98 and v96 - v49 > 0.2 then
												v49 = v96
												l_screen_0.player.LightColor = Color3.fromRGB(150, 90, 90)
												l_screen_0.exe.LightColor = Color3.fromRGB(150, 90, 90)
												l_parallax_0.ImageColor3 = Color3.fromRGB(45, 45, 45)
												l_parallax_0.parallax_B.ImageColor3 = Color3.fromRGB(45, 45, 45)
												local v99 = v8:Create(l_screen_0.player, v36, {
													LightColor = Color3.fromRGB(33, 33, 33)
												})
												local v100 = v8:Create(l_screen_0.exe, v36, {
													LightColor = Color3.fromRGB(33, 33, 33)
												})
												local v101 = v8:Create(l_parallax_0, v36, {
													ImageColor3 = Color3.fromRGB(0, 0, 0)
												})
												local v102 = v8:Create(l_parallax_0.parallax_B, v36, {
													ImageColor3 = Color3.fromRGB(0, 0, 0)
												})
												v99:Play()
												v100:Play()
												v101:Play()
												v102:Play()
											end
										end
										if v96 == 9.7 or v96 == 9.8 then
											l_screen_0.player.LightColor = Color3.fromRGB(150, 90, 90)
											v8:Create(l_screen_0.transition, v38, {
												BackgroundTransparency = 0
											}):Play()
										end
										task.wait(0.1)
										v55 = false
									end
								end)
								l_v74_0 = v7.RenderStepped:Connect(function() --[[ Line: 423 ]]
									-- upvalues: v54 (ref), l_button_0 (ref)
									if v54 == false then
										v54 = true
										if l_button_0.text.Visible == true then
											l_button_0.text.Visible = false
										else
											l_button_0.text.Visible = true
										end
										task.wait(0.5)
										v54 = false
									end
								end)
								l_v75_0 = v45.Changed:Connect(function() --[[ Line: 448 ]]
									-- upvalues: v45 (ref), l_parallax_0 (ref)
									if v45.PlaybackState == Enum.PlaybackState.Completed then
										l_parallax_0.Position = UDim2.new(0, 0, 0, 0)
										v45:Play()
									end
								end)
								l_v77_0 = v7.RenderStepped:Connect(function() --[[ Line: 461 ]]
									-- upvalues: v53 (ref), v51 (ref), v59 (ref), v52 (ref), v60 (ref), l_hands_0 (ref), v40 (ref), v8 (ref), v35 (ref), v41 (ref), l_introStatic_0 (ref), l_static_0 (ref)
									if v53 == false then
										v53 = true
										if v51 + 1 <= #v59 then
											v51 = v51 + 1
										else
											v51 = 1
										end
										if v52 + 1 <= #v60 then
											v52 = v52 + 1
										else
											v52 = 1
										end
										local l_Position_3 = l_hands_0.rightPos.Position
										local l_Position_4 = l_hands_0.leftPos.Position
										v40 = v8:Create(l_hands_0.right, v35, {
											Rotation = -math.random(0, 25)
										})
										v41 = v8:Create(l_hands_0.left, v35, {
											Rotation = math.random(0, 25)
										})
										local v105 = math.random(-17, 17) / 1000
										local v106 = math.random(-17, 17) / 1000
										local v107 = math.random(-15, 15) / 1000
										local v108 = math.random(-15, 15) / 1000
										l_hands_0.right.Position = l_Position_3 + UDim2.new(v105, 0, v107, 0)
										l_hands_0.left.Position = l_Position_4 + UDim2.new(v106, 0, v108, 0)
										v40:Play()
										v41:Play()
										l_introStatic_0.Image = "rbxassetid://" .. v60[v52][1]
										l_introStatic_0.Rotation = v60[v52][2]
										l_static_0.Image = "rbxassetid://" .. v59[v51]
										task.wait(0.05)
										v53 = false
									end
								end)
								l_v78_0 = v13:GetPropertyChangedSignal("Value"):Connect(function() --[[ Line: 534 ]]
									-- upvalues: v13 (ref), v3 (ref)
									if v13.Value == true then
										v3.Visible = false
									end
								end)
								l_v79_0 = l_screen_0.button.MouseButton1Click:Connect(function() --[[ Line: 545 ]]
									-- upvalues: v0 (ref)
									v0.continued("continued", Enum.UserInputState.Begin)
								end)
								l_v80_0 = v7.Stepped:Connect(function() --[[ Line: 551 ]]
									-- upvalues: v46 (ref), v50 (ref), l_timer_0 (ref), l_title_0 (ref), v14 (ref), l_v76_0 (ref), v7 (ref), v48 (ref), v8 (ref), v35 (ref), l_Position_0 (ref), v47 (ref), l_v79_0 (ref), l_v74_0 (ref), l_v80_0 (ref), l_screen_0 (ref), v17 (ref), v12 (ref), v3 (ref)
									if v46 == false then
										v46 = true
										v50 = v50 - 1
										if v50 <= 3 then
											l_timer_0.TextColor3 = Color3.fromRGB(255, 0, 0)
											l_title_0.ImageColor3 = Color3.fromRGB(255, 0, 0)
											v14.countdown:Play()
										else
											l_timer_0.TextColor3 = Color3.fromRGB(255, 255, 255)
										end
										if l_v76_0 == nil and v50 <= 6 and v50 > 0 then
											l_v76_0 = v7.RenderStepped:Connect(function() --[[ Line: 580 ]]
												-- upvalues: v50 (ref), v48 (ref), v8 (ref), l_timer_0 (ref), v35 (ref), l_Position_0 (ref), v47 (ref)
												if v50 <= 6 then
													local v109 = math.random(-v48, v48) / 1000
													local v110 = math.random(-v48, v48) / 1000
													v8:Create(l_timer_0, v35, {
														Position = UDim2.new(l_Position_0.X.Scale + v109, 0, l_Position_0.Y.Scale + v110, 0)
													}):Play()
												end
												if v47 == false then
													v47 = true
													if v50 > 2 then
														v48 = v48 + 1
													elseif v48 > 0 then
														v48 = v48 - 1
													end
													task.wait(0.1)
													v47 = false
												end
											end)
										end
										if v50 <= 0 then
											if l_v79_0 ~= nil then
												l_v79_0:Disconnect()
												l_v79_0 = nil
											end
											if l_v74_0 ~= nil then
												l_v74_0:Disconnect()
												l_v74_0 = nil
											end
											l_v80_0:Disconnect()
											l_v80_0 = nil
											l_screen_0.Visible = false
											v10:FireServer("Shatter") -- MANDAMOS SHATTER AL SERVER
											local v111 = v17.findCurrentMap()
											v17.requestEnviroment(v111, "bypass")
											task.delay(5, function() --[[ Line: 654 ]]
												-- upvalues: v12 (ref), v3 (ref)
												v12.Visible = true
												v3.Visible = false
											end)
										end
										l_screen_0.timer.Text = v50
										task.wait(1)
										v46 = false
									end
								end)
								l_v81_0 = v3:GetPropertyChangedSignal("Visible"):Connect(function() --[[ Line: 674 ]]
									-- upvalues: v3 (ref), l_v81_0 (ref), l_v78_0 (ref), l_v79_0 (ref), l_v80_0 (ref), l_v77_0 (ref), l_v76_0 (ref), l_v73_0 (ref), l_v75_0 (ref), l_v74_0 (ref)
									if v3.Visible == false then
										l_v81_0:Disconnect()
										l_v81_0 = nil
										l_v78_0:Disconnect()
										l_v78_0 = nil
										if l_v79_0 ~= nil then
											l_v79_0:Disconnect()
											l_v79_0 = nil
										end
										if l_v80_0 ~= nil then
											l_v80_0:Disconnect()
											l_v80_0 = nil
										end
										if l_v77_0 ~= nil then
											l_v77_0:Disconnect()
											l_v77_0 = nil
										end
										if l_v76_0 ~= nil then
											l_v76_0:Disconnect()
											l_v76_0 = nil
										end
										if l_v73_0 ~= nil then
											l_v73_0:Disconnect()
											l_v73_0 = nil
										end
										if l_v75_0 ~= nil then
											l_v75_0:Disconnect()
											l_v75_0 = nil
										end
										if l_v74_0 ~= nil then
											l_v74_0:Disconnect()
											l_v74_0 = nil
										end
									end
								end)
								l_parallax_0.Position = UDim2.new(0, 0, 0, 0)
								v45:Play()
								v42:Play()
								v43:Play()
							end
						end
					end)
				end
			end)
			return
		else
			if v19.Value == "doubleTrouble" then
				task.delay(3, function() --[[ Line: 768 ]]
					-- upvalues: v12 (ref)
					v12.Visible = true
				end)
			end
			return
		end
	end
	v56 = v13:GetPropertyChangedSignal("Value"):Connect(function() --[[ Line: 777 ]]
		-- upvalues: v13 (copy), v3 (copy), v14 (copy)
		if v13.Value == true then
			v3.Visible = false
			v14.death:Stop()
		end
	end)
	    v57 = v9:GetAttributeChangedSignal("isDead"):Connect(function() --[[ Line: 794 ]]
        -- upvalues: v9 (copy), v0 (ref)
        if v9:GetAttribute("isDead") == true then
            local l_Player_0 = game:GetService("Players").LocalPlayer
            local l_Char_0 = l_Player_0.Character
            
            -- [FIX] Detectamos Amy Prime O Amy Spectr
            local l_IsPrime_0 = l_Char_0 and (l_Char_0:GetAttribute("IsAmyPrime") == true or l_Char_0:HasTag("amyspectr"))
            local l_Det_0 = l_Char_0 and (l_Char_0:GetAttribute("DeterminationMeter") or 0)
            local l_IsTest_0 = l_Player_0:GetAttribute("TestSoulContinue") == true

            -- [FIX] Si es Prime o Spectr, SIEMPRE llamamos a la pantalla de continuar
            if l_IsPrime_0 or l_Det_0 >= 100 or l_IsTest_0 then
                v0.callContinueScreen()
            else
                v0.skipToSpectate()
            end
        end
    end)
	v58 = v2.Died:Connect(function() --[[ Line: 805 ]]
		-- upvalues: v5 (copy)
		v5:UnbindAction("continued")
	end)

	-- [ARREGLO DE SINCRONIZACIÓN Y EXPRESIÓN]: Escuchamos cuando el servidor dice "despierta" (alma unida al pecho)
	local soulTestRemote = game:GetService("ReplicatedStorage"):WaitForChild("remotes"):WaitForChild("SoulContinueTest", 5)
	if soulTestRemote then
		soulTestRemote.OnClientEvent:Connect(function(action)
			if action == "WakeUp" then
				v9:SetAttribute("isDead", false)
				v20.setDefaultOffset()

				-- [NUEVO]: Solicitamos de forma limpia la expresión "tired" al revivir
				local expressionsRemote = game:GetService("ReplicatedStorage"):WaitForChild("remotes"):FindFirstChild("expressions")
				if expressionsRemote then
					expressionsRemote:FireServer("tired")
				end
			end
		end)
	end
end
return v0