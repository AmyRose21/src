local v0 = {};

v0.setHealthbarVariables = function(v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, _, v12, v13, v14, v15, _, v17, v18, _, v20, v21, v22)
	local v23 = v14.requestAsset("healthbarTextures", "staticTexture");
	local l_list_0 = v3.list;
	local v25 = TweenInfo.new(0.15, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false, 0);
	local v26 = TweenInfo.new(0.4, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0);
	local _ = TweenInfo.new(0.3, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 1e999, true, 0);
	local v28 = TweenInfo.new(0.6, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false, 0);
	local v29 = TweenInfo.new(0.1, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0);
	local v30 = TweenInfo.new(0.3, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0);
	local v31 = TweenInfo.new(0.25, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false, 0);
	local v32 = {
		{
			9685346757, 
			Color3.fromRGB(232, 0, 0)
		}, 
		{
			9685348010, 
			Color3.fromRGB(221, 0, 0)
		}
	};

	local function buildEvasionBarUI(evasionMeter, l_healthbar_0, l_bar_0, l_background_0, l_health_1, l_number_0, l_healthIcon_0)
		if not (evasionMeter and l_healthbar_0 and l_bar_0 and l_background_0 and l_health_1 and l_number_0 and l_healthIcon_0) then return end

		l_healthbar_0.ClipsDescendants = false
		local evasionBar = Instance.new("Frame")
		evasionBar.Name = "evasionBar"
		evasionBar.Size = l_bar_0.Size
		evasionBar.BackgroundTransparency = 1
		evasionBar.ZIndex = l_bar_0.ZIndex + 10
		evasionBar.Position = UDim2.new(l_bar_0.Position.X.Scale, l_bar_0.Position.X.Offset, l_bar_0.Position.Y.Scale + 0.42, l_bar_0.Position.Y.Offset)
		evasionBar.Parent = l_healthbar_0

		local evasionBackground = Instance.new("ImageLabel")
		evasionBackground.Name = "background"
		evasionBackground.Size = UDim2.new(1, 0, 1, 0)
		evasionBackground.BackgroundTransparency = 1
		evasionBackground.Image = l_background_0.Image
		evasionBackground.ImageColor3 = Color3.fromRGB(0, 0, 0)
		evasionBackground.ScaleType = l_background_0.ScaleType
		evasionBackground.SliceCenter = l_background_0.SliceCenter
		evasionBackground.ZIndex = evasionBar.ZIndex + 1
		evasionBackground.Parent = evasionBar

		local maxEva = evasionMeter:GetAttribute("maxEvasion") or 50
		local evasionFill = Instance.new("ImageLabel")
		evasionFill.Name = "evasionFill"
		evasionFill.Size = UDim2.new(math.clamp(evasionMeter.Value / maxEva, 0, 1), 0, 0.28, 0)
		evasionFill.Position = UDim2.new(0, 0, 0.36, 0)
		evasionFill.BackgroundTransparency = 1
		evasionFill.Image = l_health_1.Image
		evasionFill.ImageColor3 = Color3.fromRGB(0, 100, 255)
		evasionFill.ScaleType = l_health_1.ScaleType
		evasionFill.TileSize = l_health_1.TileSize
		evasionFill.ZIndex = evasionBar.ZIndex + 2
		evasionFill.Parent = evasionBar

		local evasionStroke = Instance.new("UIStroke")
		evasionStroke.Color = Color3.fromRGB(0, 50, 150)
		evasionStroke.Thickness = 2
		evasionStroke.Parent = evasionFill

		local evasionNumber = Instance.new("TextLabel")
		evasionNumber.Name = "evasionNumber"
		evasionNumber.Size = l_number_0.Size
		evasionNumber.Position = l_number_0.Position + UDim2.new(0, 0, -0.1, 0)
		evasionNumber.BackgroundTransparency = 1
		evasionNumber.Text = tostring(math.floor(evasionMeter.Value))
		evasionNumber.TextColor3 = Color3.fromRGB(100, 200, 255)
		evasionNumber.Font = l_number_0.Font
		evasionNumber.TextScaled = true
		evasionNumber.ZIndex = evasionBar.ZIndex + 3
		evasionNumber.Parent = evasionBar

		local evasionNumberStroke = Instance.new("UIStroke")
		evasionNumberStroke.Name = "stroke"
		evasionNumberStroke.Color = Color3.fromRGB(0, 30, 80)
		evasionNumberStroke.Thickness = 2
		evasionNumberStroke.Parent = evasionNumber

		local evasionIcon = Instance.new("ImageLabel")
		evasionIcon.Name = "evasionIcon"
		evasionIcon.Size = l_healthIcon_0.Size
		evasionIcon.Position = l_healthIcon_0.Position + UDim2.new(0, 0, 0.35, 0)
		evasionIcon.BackgroundTransparency = 1
		evasionIcon.Image = "rbxassetid://18554710455"
		evasionIcon.ImageColor3 = Color3.fromRGB(100, 200, 255)
		evasionIcon.ZIndex = evasionBar.ZIndex + 3
		evasionIcon.Parent = evasionBar

		l_bar_0:GetPropertyChangedSignal("Position"):Connect(function()
			if evasionBar.Parent then
				evasionBar.Position = UDim2.new(l_bar_0.Position.X.Scale, l_bar_0.Position.X.Offset, l_bar_0.Position.Y.Scale + 0.28, l_bar_0.Position.Y.Offset)
			end
		end)

		evasionMeter:GetPropertyChangedSignal("Value"):Connect(function()
			if not evasionFill or not evasionFill.Parent then return end
			local mEva = evasionMeter:GetAttribute("maxEvasion") or 50
			local pct = math.clamp(evasionMeter.Value / mEva, 0, 1)
			evasionFill:TweenSize(UDim2.new(pct, 0, 0.28, 0), "Out", "Sine", 0.2, true)
			evasionNumber.Text = tostring(math.floor(evasionMeter.Value))

			if evasionMeter.Value <= 0 then
				evasionFill.ImageColor3 = Color3.fromRGB(60, 60, 80)
				evasionNumber.TextColor3 = Color3.fromRGB(100, 100, 120)
				evasionIcon.ImageColor3 = Color3.fromRGB(100, 100, 120)
				evasionStroke.Color = Color3.fromRGB(40, 40, 60)
				evasionNumberStroke.Color = Color3.fromRGB(40, 40, 60)
			else
				evasionFill.ImageColor3 = Color3.fromRGB(0, 100, 255)
				evasionNumber.TextColor3 = Color3.fromRGB(100, 200, 255)
				evasionIcon.ImageColor3 = Color3.fromRGB(100, 200, 255)
				evasionStroke.Color = Color3.fromRGB(0, 50, 150)
				evasionNumberStroke.Color = Color3.fromRGB(0, 30, 80)
			end
		end)
	end

	v0.setNewHealthbar = function(v33, v34)
		if l_list_0:FindFirstChild(v33.Name) == nil then
			local v35: any = v7:FindFirstChild(v33.Name)
			if not v35 then
				if game:GetService("RunService"):IsStudio() then
					v35 = { Name = v33.Name, UserId = 1 }
				else
					v35 = v7:WaitForChild(v33.Name)
				end
			end
			local v36 = workspace:WaitForChild(v33.Name)
			local l_cooldowns_0 = v33:WaitForChild("cooldowns", 5) or Instance.new("Folder")
			local _ = v12.requestCurrentCharacter(v5);
			local v39 = v12.requestCurrentCharacter(v36);

			local retryCount = 0
			while not v39 and retryCount < 15 do
				task.wait(0.1)
				v39 = v12.requestCurrentCharacter(v36)
				retryCount = retryCount + 1
			end

			if v39 then
				local v40 = v10:HasTag(v36, "team1") and "team1" or v10:HasTag(v36, "team2") and "team2" or nil;
				local v41 = v10:HasTag(v5, "team1") and "team1" or v10:HasTag(v5, "team2") and "team2" or nil;
				local l_health_0 = v33:WaitForChild("health");
				local l_l_health_0_Attribute_0 = l_health_0:GetAttribute("maxHealth");
				local l_blood_0 = v33:WaitForChild("blood");
				local v45 = {
					l_health_0, 
					l_health_0.Value
				};
				local v46 = v15.setDataTable();
				local v47 = v15.checkHealthbarOwnership(v33, v5, v36, v18, v34, v41, v40);
				local v48 = nil;
				local v49 = nil;
				local v50 = nil;
				local v51 = nil;
				local v52 = nil;
				local v53 = nil;
				local v54 = nil;
				local v55 = nil;
				local v56 = nil;
				local v57 = nil;
				local v58 = nil;
				local v59 = nil;
				local v60 = nil;
				local v61 = nil;
				local v62 = nil;
				local v63 = false;
				local v64 = nil;
				local v65 = false;
				local v66 = nil;
				local v67 = nil;
				local v68 = nil;
				local v69 = nil;
				local v70 = nil;
				local v71 = nil;
				local v72 = nil;
				local l_healthbar_0 = v47:WaitForChild("healthbar");
				local l_effect_0 = l_healthbar_0.effect;
				local l_bar_0 = l_healthbar_0.bar;
				local l_username_0 = l_healthbar_0.username;
				local l_background_0 = l_healthbar_0.background;
				local l_chase_0 = l_healthbar_0.chase;
				local l_secondaryChase_0 = l_healthbar_0.secondaryChase;
				local l_minionChase_0 = l_healthbar_0.minionChase;
				local l_health_1 = l_bar_0.health;
				local l_temporalHealth_0 = l_bar_0.temporalHealth;
				local l_number_0 = l_healthbar_0.number;
				local l_healthIcon_0 = l_healthbar_0.healthIcon;
				local l_icon_0 = l_healthbar_0.icon;
				local l_dead_0 = l_healthbar_0.dead;
				local l_abilities_0 = l_healthbar_0.abilities;
				local l_first_0 = l_icon_0.first;
				local l_second_0 = l_icon_0.second;
				local l_escaped_0 = l_icon_0:FindFirstChild("escaped")
				local l_dead_1 = l_icon_0.dead;
				local l_stroke_0 = l_username_0:WaitForChild("stroke");
				local l_stroke_1 = l_number_0:WaitForChild("stroke");

				task.spawn(function()
					local evasionMeter = v33:WaitForChild("evasionMeter", 3)
					if evasionMeter then
						buildEvasionBarUI(evasionMeter, l_healthbar_0, l_bar_0, l_background_0, l_health_1, l_number_0, l_healthIcon_0)
					end
				end)

				local userStyles = {
					["SonicTheHedgehog_Dm0"] = {
						Color1 = Color3.fromRGB(0, 80, 255),
						Color2 = Color3.fromRGB(0, 255, 255)
					},
					["SophiaTH_Dm0"] = {
						Color1 = Color3.fromRGB(255, 0, 0),
						Color2 = Color3.fromRGB(100, 0, 0)
					},
					["AmyRose_Dm0"] = {
						Color1 = Color3.fromRGB(255, 20, 147),
						Color2 = Color3.fromRGB(255, 182, 193)
					},
					["wxaa_flire"] = {
						Color1 = Color3.fromRGB(255, 255, 255),
						Color2 = Color3.fromRGB(230, 230, 250)
					},
					["Galletita_rrellena"] = {
						Color1 = Color3.fromRGB(255, 140, 0),
						Color2 = Color3.fromRGB(210, 105, 30)
					}
				}

				local style = userStyles[v33.Name]
				if style then
					task.spawn(function()
						while l_username_0 and l_username_0.Parent do
							local t = tick() * 3
							local alpha = (math.sin(t) + 1) / 2 
							l_username_0.TextColor3 = style.Color1:Lerp(style.Color2, alpha)
							task.wait()
						end
					end)
				end

				v15.setHealthbarExtras(l_username_0, l_background_0, l_icon_0, v1, v2, v35, v39, v47, v33, v46, v41, v40);
				v13.setChaseAnimations(v33, l_chase_0, l_secondaryChase_0, l_minionChase_0);
				v15.setAbilityIndicators(v36, v5, v39, l_abilities_0, l_cooldowns_0, v46, v41, v40);

				local infoEntry = v46.characterInfo[v39]
				if infoEntry and infoEntry[4] then
					l_chase_0.Position = infoEntry[4]
				end

				local v94 = 0.2;
				if not v47.Visible then
					v47.Visible = true
				end
				if v36 ~= v5 and v41 == nil then
					for v95, v96 in pairs(v3.list:GetChildren()) do
						if v96 == v47 then
							v47.LayoutOrder = tonumber(100 - v95);
							v94 = v94 + v95 / 10 * 1.4;
						end;
					end;
				end;

				local totalBars = #v3.list:GetChildren()
				local listScale = v3.list:FindFirstChildOfClass("UIScale")
				if not listScale then
					listScale = Instance.new("UIScale")
					listScale.Parent = v3.list
				end

				local listLayout = v3.list:FindFirstChildOfClass("UIListLayout")
				if listLayout then
					listLayout.Padding = UDim.new(0, 18)
				end

				if totalBars > 6 then
					listScale.Scale = 6.2 / totalBars
				else
					listScale.Scale = 1
				end

				for v97, v98 in pairs(v10:GetTagged("morphed")) do
					if v98 == v36 then
						if l_background_0:FindFirstChild("pattern" .. v97) then
							l_background_0["pattern" .. v97].Visible = true;
						end;
					end;
				end;
				l_healthbar_0.Position = UDim2.new(-1.5, 0, 0, 0);
				l_healthbar_0:TweenPosition(UDim2.new(0, 0, 0, 0), Enum.EasingDirection.Out, Enum.EasingStyle.Sine, v94);
				local v100 = nil;
				do
					local l_v45_0, l_v48_0, l_v49_0, l_v50_0, l_v51_0, l_v52_0, l_v53_0, l_v54_0, l_v55_0, l_v56_0, l_v57_0, l_v58_0, l_v59_0, l_v60_0, l_v61_0, l_v62_0, l_v63_0, l_v64_0, l_v65_0, l_v66_0, l_v67_0, l_v68_0, l_v69_0, l_v70_0, l_v71_0, l_v72_0, l_v100_0 = v45, v48, v49, v50, v51, v52, v53, v54, v55, v56, v57, v58, v59, v60, v61, v62, v63, v64, v65, v66, v67, v68, v69, v70, v71, v72, v100;
					function l_v100_0(v128, v129)
						if l_v65_0 == false and (l_blood_0.Value <= 0 or l_health_0.Value <= 0) then
							l_v65_0 = true;
							v15.modifyBackgroundStains(l_background_0, Color3.fromRGB(150, 0, 0), 0);
						end;

						local currentMaxHealth = l_health_0:GetAttribute("maxHealth") or l_l_health_0_Attribute_0
						if l_health_0.Value + (l_health_0:GetAttribute("temporalHealth") or 0) > currentMaxHealth then
							l_v68_0 = v9:Create(l_temporalHealth_0, v25, {
								Position = UDim2.new(-(-(currentMaxHealth / currentMaxHealth) + 1), 0, 0.31, 0)
							});
						else
							l_v68_0 = v9:Create(l_temporalHealth_0, v25, {
								Position = UDim2.new(-(-((l_health_0.Value + (l_health_0:GetAttribute("temporalHealth") or 0)) / currentMaxHealth) + 1), 0, 0.31, 0)
							});
						end;
						l_v68_0:Play();

						if l_health_0.Value > 0 and v36 ~= v5 and not v10:HasTag(v36, "exe") and not v10:HasTag(v5, "exe") and (v41 == nil or v41 == v40) then
							l_abilities_0.Visible = true;
						end;
						if v33:FindFirstChild("escaped") then
							if v128 == true and l_list_0.Visible == true then
								v4.escaped:Play();
							end;
							l_health_1.Image = v14.requestAsset("healthbarTextures", "bloodTexture");
							l_health_1.ImageColor3 = Color3.fromRGB(0, 255, 0);
							l_temporalHealth_0.Visible = false;
							if l_bar_0 and l_bar_0:FindFirstChild("stroke") then
								l_bar_0:FindFirstChild("stroke").Color = Color3.fromRGB(0, 85, 0);
							end
							l_health_1.TileSize = UDim2.new(0.6, 0, 1, 0);
							for _, v131 in pairs(l_icon_0:GetChildren()) do
								if v131.ClassName == "UIGradient" then
									v131.Enabled = false;
								end;
							end;
							if l_escaped_0 then l_escaped_0.Enabled = true; end
							l_icon_0.Image = "rbxassetid://" .. v14.requestAsset("characterIcons", v39, 3);
							l_number_0.Visible = false;
							l_healthIcon_0.Visible = false;
							l_username_0.TextColor3 = Color3.fromRGB(170, 255, 127);
							v15.disconnectStuff({
								l_v50_0, 
								l_v51_0, 
								l_v52_0, 
								l_v53_0, 
								l_v55_0, 
								l_v56_0, 
								l_v57_0, 
								l_v58_0, 
								l_v61_0, 
								l_v59_0, 
								l_v60_0, 
								l_v62_0, 
								nil
							});
							l_abilities_0.Visible = false;
						elseif l_health_0.Value <= 0 and l_blood_0.Value <= 0 and not v10:HasTag(v36, "exe") or v129 == "deadState" then
							if l_escaped_0 and l_escaped_0.Enabled == false then
								if l_healthbar_0:GetAttribute("shaking") == true then
									l_healthbar_0:SetAttribute("cancelShake", true);
								end;
								if v128 == true then
									v15.shakeHealthbar(l_healthbar_0, 5, 15, 7);
									if l_list_0.Visible == true then
										v4.died:Play();
									end;
								end;
								l_first_0.Enabled = false;
								l_second_0.Enabled = false;
								l_dead_1.Enabled = true;
								l_username_0.TextColor3 = Color3.fromRGB(255, 255, 255);
								l_temporalHealth_0.Visible = false;
								l_dead_0.Visible = true;
								local v132 = math.random(1, #l_dead_0:GetChildren() - 1);
								for _, v134 in pairs(l_dead_0:GetChildren()) do
									if v134.Name == "pattern" .. v132 then
										v134.Visible = true;
									end;
								end;
								v15.modifyBackgroundStains(l_background_0, Color3.fromRGB(150, 0, 0), 0);
								l_bar_0.ImageColor3 = Color3.fromRGB(0, 0, 0);
								l_background_0.ImageColor3 = Color3.fromRGB(100, 0, 0);
								l_abilities_0.Visible = false;
								l_health_1.Visible = false;
								l_number_0.Visible = false;
								l_healthIcon_0.Visible = false;
							end;
						elseif v10:HasTag(v36, "exe") then
							l_username_0.TextColor3 = Color3.fromRGB(255, 0, 0);
							l_background_0.ImageColor3 = Color3.fromRGB(0, 0, 0);
							l_dead_0.Visible = false;
							if l_escaped_0 then l_escaped_0.Enabled = false; end

							local isSpecial = v36:GetAttribute("IsAmyPrime") or v36:GetAttribute("DivaDoll") or v36:GetAttribute("IsSallyTrue") or v36:GetAttribute("IsSonicPrime")
							if isSpecial then
								l_icon_0.Image = "rbxassetid://" .. v14.requestAsset("characterIcons", v39, 1);
								for _, v136 in pairs(l_icon_0:GetChildren()) do
									if v136.Name == "first" then
										v136.Enabled = true;
									else
										v136.Enabled = false;
									end;
								end;
							else
								l_icon_0.Image = "rbxassetid://" .. v14.requestAsset("characterIcons", v39, 2);
								for _, v136 in pairs(l_icon_0:GetChildren()) do
									if v136.Name ~= "second" then
										v136.Enabled = false;
									else
										v136.Enabled = true;
									end;
								end;
							end;

							v15.modifyBackgroundStains(l_background_0, Color3.fromRGB(150, 0, 0), 0);
							l_bar_0.ImageColor3 = Color3.fromRGB(0, 0, 0);
							l_abilities_0.Visible = false;
							l_health_1.Visible = true;
							l_number_0.Visible = true;
							l_healthIcon_0.Visible = true;
							l_health_1.Image = v14.requestAsset("healthbarTextures", "bloodTexture");
							l_health_1.ImageColor3 = Color3.fromRGB(150, 0, 0);

							local currentMaxHealth = l_health_0:GetAttribute("maxHealth") or l_l_health_0_Attribute_0
							l_v54_0 = v9:Create(l_health_1, v25, {
								Position = UDim2.new(-(-(l_health_0.Value / currentMaxHealth) + 1), 0, 0.28, 0)
							});
							l_number_0.Text = tostring(math.ceil(l_health_0.Value));
							l_number_0.TextColor3 = Color3.fromRGB(255, 100, 100);
							l_stroke_1.Color = Color3.fromRGB(50, 0, 0);
						elseif l_health_0.Value > 0 and v33:FindFirstChild("shieldHealth") == nil and v33:FindFirstChild("hallucinations") == nil then
							local currentMaxHealth = l_health_0:GetAttribute("maxHealth") or l_l_health_0_Attribute_0
							l_v54_0 = v9:Create(l_health_1, v25, {
								Position = UDim2.new(-(-(l_health_0.Value / currentMaxHealth) + 1), 0, 0.28, 0)
							});
							l_v64_0 = nil;

							-- [FIX] Ocultar la raya roja de muerte al ser revivido
							if l_dead_0 then
								l_dead_0.Visible = false;
								for _, pattern in ipairs(l_dead_0:GetChildren()) do
									if pattern:IsA("Frame") or pattern:IsA("ImageLabel") then
										pattern.Visible = false;
									end;
								end;
							end;
							if l_dead_1 then
								l_dead_1.Enabled = false;
							end;

							if l_escaped_0 then l_escaped_0.Enabled = false end
							l_username_0.TextColor3 = Color3.fromRGB(255, 255, 255);
							l_stroke_0.Color = Color3.fromRGB(0, 0, 0);
							l_number_0.Text = tostring(math.ceil(l_health_0.Value + (l_health_0:GetAttribute("temporalHealth") or 0)));
							l_number_0.TextColor3 = Color3.fromRGB(255, 255, 255);
							l_number_0.stroke.Color = Color3.fromRGB(170, 0, 0);
							l_number_0.Visible = true;
							l_healthIcon_0.Visible = true;
							for _, v131 in pairs(l_icon_0:GetChildren()) do
								if v131.ClassName == "UIGradient" then
									v131.Enabled = false;
								end;
							end;
							if l_health_1.Image ~= v14.requestAsset("healthbarTextures", "healthTexture") then
								l_temporalHealth_0.Visible = true;
								l_icon_0.Image = "rbxassetid://" .. v14.requestAsset("characterIcons", v39, 1);
							end;
							if v10:HasTag(v36, "bleeding") and l_health_1.Image ~= v14.requestAsset("healthbarTextures", "bleedingTexture") then
								v15.shakeHealthbar(l_healthbar_0, "infinite", 1.5, 1);
								l_health_1.Image = v14.requestAsset("healthbarTextures", "bleedingTexture");
							elseif not v10:HasTag(v36, "bleeding") and l_health_1.Image ~= v14.requestAsset("healthbarTextures", "healthTexture") then
								if l_healthbar_0:GetAttribute("shaking") == true then
									l_healthbar_0:SetAttribute("cancelShake", true);
								end;
								l_health_1.Image = v14.requestAsset("healthbarTextures", "healthTexture");
							end;
							if l_blood_0.Value <= 0 then
								if v10:HasTag("injured") then
									l_first_0.Enabled = false;
									l_second_0.Enabled = true;
								else
									l_first_0.Enabled = true;
									l_second_0.Enabled = false;
								end
							end;
							if not v10:HasTag(v36, "bleeding") then
								l_health_1.ImageColor3 = Color3.fromRGB(150, 0, 0);
							else
								l_health_1.ImageColor3 = Color3.fromRGB(100, 0, 0);
							end;
							l_background_0.ImageColor3 = Color3.fromRGB(0, 0, 0);
							l_bar_0.ImageColor3 = Color3.fromRGB(0, 0, 0);
							if l_v45_0[2] - l_health_0.Value >= 5 then
								if l_v66_0 ~= nil then
									l_v66_0:Cancel();
								end;
								v15.shakeHealthbar(l_healthbar_0, 5, 15, 7);
								l_icon_0.ImageColor3 = Color3.fromRGB(255, 40, 20);
								if l_chase_0.BackgroundColor3 == Color3.fromRGB(0, 255, 0) then
									l_chase_0.BackgroundColor3 = Color3.fromRGB(255, 255, 0);
									local l_Position_0 = l_chase_0.left.Position;
									local l_Position_1 = l_chase_0.right.Position;
									l_v70_0 = v9:Create(l_chase_0.left, v29, {
										Position = UDim2.new(-0.143, 0, 0.078, 0)
									}):Play();
									l_v71_0 = v9:Create(l_chase_0.right, v29, {
										Position = UDim2.new(0.069, 0, -0.03, 0)
									}):Play();
									local l_l_Position_0_0 = l_Position_0 ;
									local l_l_Position_1_0 = l_Position_1 ;
									task.delay(0.1, function()
										l_v70_0 = v9:Create(l_chase_0.left, v30, {
											Position = l_l_Position_0_0
										}):Play();
										l_v71_0 = v9:Create(l_chase_0.right, v30, {
											Position = l_l_Position_1_0
										}):Play();
										task.delay(0.3, function()
											if l_chase_0.BackgroundColor3 == Color3.fromRGB(255, 255, 0) then
												l_chase_0.BackgroundColor3 = Color3.fromRGB(0, 255, 0);
											end;
										end);
									end);
								end;
								l_icon_0.Image = "rbxassetid://" .. v14.requestAsset("characterIcons", v39, 4);
								task.delay(0.6, function()
									if v33:FindFirstChild("escaped") == nil and l_chase_0.BackgroundColor3 == Color3.fromRGB(255, 0, 0) then
										l_icon_0.Image = "rbxassetid://" .. v14.requestAsset("characterIcons", v39, 1);
									end;
									l_v66_0 = v9:Create(l_icon_0, v28, {
										ImageColor3 = Color3.fromRGB(255, 255, 255)
									});
									l_v66_0:Play();
								end);
								l_background_0.ImageColor3 = Color3.fromRGB(150, 0, 0);
								l_v69_0 = v9:Create(l_background_0, v28, {
									ImageColor3 = Color3.fromRGB(0, 0, 0)
								});
								l_v69_0:Play();
								local l_ImageLabel_0 = Instance.new("ImageLabel");
								local v142 = math.random(1, #v32);
								l_ImageLabel_0.BackgroundTransparency = 1;
								l_ImageLabel_0.Image = "rbxassetid://" .. v32[v142][1];
								l_ImageLabel_0.ImageColor3 = v32[v142][2];
								l_ImageLabel_0.ZIndex = 0;
								l_ImageLabel_0.Size = UDim2.new(0.4, 0, 2.3, 0);
								l_ImageLabel_0.Position = UDim2.new(math.random(7, 65) / 100, 0, -0.4, 0);
								l_ImageLabel_0.Rotation = math.random(0, 360);
								l_ImageLabel_0.Parent = l_healthbar_0.splatBackground;
								local v143 = v9:Create(l_ImageLabel_0, v28, {
									ImageTransparency = 0.75
								});
								task.delay(4, function()
									v143:Play();
								end);
								v6:AddItem(v143, 1);
							end;
							l_health_1.TileSize = UDim2.new(1, 0, 5, 0);
							l_v45_0 = {
								l_health_0, 
								l_health_0.Value
							};
							if l_health_0.Value > 65 and l_number_0.TextColor3 ~= Color3.fromRGB(255, 255, 255) then
								l_number_0.TextColor3 = Color3.fromRGB(255, 255, 255);
								l_stroke_1.Color = Color3.fromRGB(45, 41, 85);
							elseif l_health_0.Value <= 65 and l_health_0.Value > 30 and l_number_0.TextColor3 ~= Color3.fromRGB(255, 255, 0) then
								l_number_0.TextColor3 = Color3.fromRGB(255, 255, 0);
								l_stroke_1.Color = Color3.fromRGB(116, 39, 0);
							elseif l_health_0.Value <= 30 and l_health_0.Value > 9 and l_number_0.TextColor3 ~= Color3.fromRGB(255, 90, 90) then
								l_number_0.TextColor3 = Color3.fromRGB(255, 90, 90);
								l_stroke_1.Color = Color3.fromRGB(66, 22, 0);
							elseif l_health_0.Value <= 9 and l_number_0.TextColor3 ~= Color3.fromRGB(0, 0, 0) then
								l_number_0.TextColor3 = Color3.fromRGB(0, 0, 0);
								l_stroke_1.Color = Color3.fromRGB(200, 0, 0);
							end;
						elseif l_health_0.Value > 0 and v33:FindFirstChild("hallucinations") then
							local l_hallucinations_0 = v33.hallucinations;
							local v145 = false;
							local v146 = 1;
							local currentMaxHealth = l_health_0:GetAttribute("maxHealth") or l_l_health_0_Attribute_0
							l_v54_0 = v9:Create(l_health_1, v25, {
								Position = UDim2.new(-(-(l_health_0.Value / currentMaxHealth) + 1), 0, 0.28, 0)
							});
							l_number_0.Text = tostring(math.ceil(l_health_0.Value));
							if l_escaped_0 then l_escaped_0.Enabled = false; end
							l_temporalHealth_0.Visible = false;
							l_healthbar_0.static.Visible = true;
							l_icon_0.Image = "rbxassetid://" .. v14.requestAsset("characterIcons", v39, 4);
							l_health_1.TileSize = UDim2.new(2, 0, 10, 0);
							do
								local l_v145_0, l_v146_0 = v145, v146;
								if l_v60_0 == nil then
									local v149 = nil;
									l_health_1.ImageColor3 = Color3.fromRGB(255, 0, 0);
									l_stroke_1.Color = Color3.fromRGB(0, 0, 0);
									do
										local l_v149_0 = v149;
										l_v149_0 = l_hallucinations_0.Destroying:Connect(function()
											l_v149_0:Disconnect();
											l_v149_0 = nil;
											l_v60_0:Disconnect();
											l_v60_0 = nil;
											l_health_1.ImageColor3 = Color3.fromRGB(255, 0, 0);
											l_healthbar_0.static.Visible = false;
											l_v100_0();
										end);
										l_v60_0 = v8.Stepped:Connect(function()
											if l_v145_0 == false then
												l_v145_0 = true;
												if l_v146_0 + 1 <= #v23 then
													l_v146_0 = l_v146_0 + 1;
												else
													l_v146_0 = 1;
												end;
												l_healthbar_0.static.Image = v23[l_v146_0];
												l_health_1.Image = v23[l_v146_0];
												task.wait(0.05);
												l_v145_0 = false;
											end;
										end);
									end;
								end;
							end;
						elseif l_health_0.Value > 0 and v33:FindFirstChild("shieldHealth") then
							local l_shieldHealth_0 = v33.shieldHealth;
							l_v54_0 = v9:Create(l_health_1, v25, {
								Position = UDim2.new(-(-(l_shieldHealth_0.Value / 30) + 1), 0, 0.28, 0)
							});
							l_v54_0:Play();
							l_username_0.TextColor3 = Color3.fromRGB(255, 255, 255);
							l_number_0.Text = tostring(math.ceil(l_shieldHealth_0.Value));
							l_number_0.TextColor3 = Color3.fromRGB(255, 255, 255);
							l_number_0.stroke.Color = Color3.fromRGB(0, 40, 60);
							if l_escaped_0 then l_escaped_0.Enabled = false; end
							l_temporalHealth_0.Visible = false;
							l_health_1.ImageColor3 = Color3.fromRGB(255, 255, 255);
							l_health_1.TileSize = UDim2.new(1, 0, 1, 0);
							if l_health_1.Image ~= v14.requestAsset("healthbarTextures", "shieldTexture") then
								l_health_1.Image = v14.requestAsset("healthbarTextures", "shieldTexture");
							end;
						elseif l_health_0.Value <= 0 and l_blood_0.Value > 0 then
							l_v54_0 = v9:Create(l_health_1, v25, {
								Position = UDim2.new(-(-(l_blood_0.Value / 300) + 1), 0, 0.28, 0)
							});
							for _, v153 in pairs(v3:GetDescendants()) do
								if v153.Parent == l_background_0 and v153.ClassName == "Frame" and v153.Visible == true then
									for _, v155 in pairs(v153:GetChildren()) do
										v155.ImageColor3 = Color3.fromRGB(200, 0, 0);
									end;
								end;
							end;
							local asset = v14.requestAsset("characterIcons", v39, 4)
							if typeof(asset) == "string" then
								l_icon_0.Image = "rbxassetid://" .. asset
							end
							if l_escaped_0 then l_escaped_0.Enabled = false; end
							l_abilities_0.Visible = false;
							l_first_0.Enabled = false;
							l_second_0.Enabled = true;
							l_number_0.Text = tostring(math.ceil(l_blood_0.Value));
							l_stroke_1.Color = Color3.fromRGB(0, 0, 0);
							l_stroke_0.Color = Color3.fromRGB(85, 0, 0);
							l_username_0.TextColor3 = Color3.fromRGB(255, 255, 255);
							l_health_1.ImageColor3 = Color3.fromRGB(255, 100, 100);
							l_bar_0.ImageColor3 = Color3.fromRGB(0, 0, 0);
							l_health_1.TileSize = UDim2.new(0.6, 0, 1, 0);
							if v33:FindFirstChild("beingCamped") and l_v64_0 ~= true then
								l_v64_0 = true;
								l_number_0.TextColor3 = Color3.fromRGB(255, 255, 255);
								l_background_0.ImageColor3 = Color3.fromRGB(0, 0, 0);
							elseif v33:FindFirstChild("beingCamped") == nil and l_v64_0 ~= false then
								l_v64_0 = false;
								l_number_0.TextColor3 = Color3.fromRGB(255, 110, 110);
								l_background_0.ImageColor3 = Color3.fromRGB(70, 0, 0);
							end;
							if l_v45_0[2] - l_blood_0.Value >= 10 and l_blood_0.Value > 0 then
								v15.shakeHealthbar(l_healthbar_0, 5, 15, 7);
							end;
							if l_blood_0.Value <= 100 then
								l_number_0.TextColor3 = Color3.fromRGB(255, 0, 0);
								l_stroke_1.Color = Color3.fromRGB(100, 0, 0);
								if l_v63_0 == false then
									v15.shakeHealthbar(l_healthbar_0, "infinite", 1.5, 1);
									l_v63_0 = true;
								end;
							end;
							l_v45_0 = {
								l_blood_0, 
								l_blood_0.Value
							};
							if l_healthbar_0:FindFirstChild("downedEffect") == nil and l_healthbar_0.Parent ~= nil then
								local v156 = l_effect_0:Clone();
								v156.Name = "downedEffect";
								v156.Size = l_bar_0.Size;
								v156.Visible = true;
								v156.Parent = l_healthbar_0;
								l_v67_0 = v9:Create(v156, v26, {
									ImageTransparency = 1, 
									Position = UDim2.new(0.072, 0, -0.028, 0), 
									Size = UDim2.new(0.98, 0, 1.195, 0)
								});
								l_v67_0:Play();
								v6:AddItem(v156, 0.5);
							end;
							if l_health_1.Image ~= v14.requestAsset("healthbarTextures", "bloodTexture") then
								l_health_1.Image = v14.requestAsset("healthbarTextures", "bloodTexture");
								if l_healthbar_0:GetAttribute("shaking") == true then
									l_healthbar_0:SetAttribute("cancelShake", true);
								end;
								v15.shakeHealthbar(l_healthbar_0, 5, 15, 7);
							end;
						end;
						if l_v54_0 ~= nil then
							l_v54_0:Play();
						end;
					end;
					l_v100_0();
					l_v50_0 = l_health_0:GetPropertyChangedSignal("Value"):Connect(function()
						if l_health_0.Value <= 0 and l_blood_0.Value <= 0 then
							l_v100_0(true);
							return;
						else
							l_v100_0();
							return;
						end;
					end);
					l_v51_0 = l_chase_0:GetPropertyChangedSignal("BackgroundColor3"):Connect(function()
						if l_chase_0.BackgroundColor3 == Color3.fromRGB(0, 255, 0) then
							l_icon_0.Image = "rbxassetid://" .. v14.requestAsset("characterIcons", v39, 4);
							return;
						else
							if l_chase_0.BackgroundColor3 == Color3.fromRGB(255, 0, 0) then
								l_icon_0.Image = "rbxassetid://" .. v14.requestAsset("characterIcons", v39, 1);
							end;
							return;
						end;
					end);
					l_v52_0 = l_health_0:GetAttributeChangedSignal("temporalHealth"):Connect(function()
						if l_health_0.Value <= 0 and l_blood_0.Value <= 0 then
							l_v100_0(true);
							return;
						else
							l_v100_0();
							return;
						end;
					end);
					l_v53_0 = l_blood_0:GetPropertyChangedSignal("Value"):Connect(function()
						if l_health_0.Value <= 0 and l_blood_0.Value <= 0 then
							l_v100_0(true);
							return;
						else
							l_v100_0();
							return;
						end;
					end);
					l_v58_0 = v33.ChildAdded:Connect(function(v157)
						if v157.Name == "grabbed" and l_list_0.Visible == true then
							v4.grabWarn:Play();
						end;
					end);
					l_v55_0 = v33.ChildAdded:Connect(function(v158)
						if v158.Name == "shieldHealth" then
							l_v100_0();
							local v159 = nil;
							local v160 = nil;
							do
								local l_v159_0, l_v160_0 = v159, v160;
								l_v159_0 = v158.Destroying:Connect(function()
									l_v100_0();
									v15.disconnectStuff({
										l_v159_0, 
										l_v160_0
									});
								end);
								l_v160_0 = v158:GetPropertyChangedSignal("Value"):Connect(l_v100_0);
							end;
						end;
					end);
					l_v56_0 = v10:GetInstanceAddedSignal("bleeding"):Connect(function(v163)
						if v163 == v36 then
							l_v100_0();
							if v163 == v5 then
								if l_v72_0 ~= nil then
									l_v72_0:Cancel();
									l_v72_0 = nil;
								end;
								l_v72_0 = v9:Create(v22, v31, {
									Saturation = -0.5, 
									TintColor = Color3.fromRGB(255, 100, 100)
								});
								l_v72_0:Play();
								v20.createImage("bleedingBorder", "rbxassetid://15629026059", Color3.fromRGB(85, 0, 0), 0, true);
							end;
							local v164 = nil;
							do
								local l_v164_0 = v164;
								l_v164_0 = v10:GetInstanceRemovedSignal("bleeding"):Connect(function(v166)
									if v166 == v36 then
										l_v164_0:Disconnect();
										l_v164_0 = nil;
										if v163 == v5 then
											local v167 = v21.findCurrentMap();
											local v168 = nil;
											l_v72_0:Cancel();
											l_v72_0 = nil;
											v21.requestEnviroment(v167);
											v168 = {
												v22.Saturation, 
												v22.TintColor
											};
											v22.Saturation = -0.5;
											v22.TintColor = Color3.fromRGB(255, 100, 100);
											l_v72_0 = v9:Create(v22, v31, {
												Saturation = v168[1], 
												TintColor = v168[2]
											});
											l_v72_0:Play();
											v20.removeImage("bleedingBorder");
										end;
										l_v100_0();
									end;
								end);
							end;
						end;
					end);
					l_v57_0 = v36.ChildAdded:Connect(function(v169)
						if v169.Name == "healTag" then
							l_v100_0();
							local v170 = nil;
							do
								local l_v170_0 = v170;
								l_v170_0 = v169.Destroying:Connect(function()
									v15.disconnectStuff({
										l_v170_0
									});
									l_v100_0();
								end);
							end;
						end;
					end);
					l_v59_0 = v33.ChildAdded:Connect(function(v172)
						if v172.Name == "beingCamped" then
							l_v100_0();
							local v173 = nil;
							do
								local l_v173_0 = v173;
								l_v173_0 = v172.Destroying:Connect(function()
									v15.disconnectStuff({
										l_v173_0
									});
									l_v100_0();
								end);
							end;
						end;
					end);
					l_v61_0 = v10:GetInstanceAddedSignal("exe"):Connect(function(v175)
						if v175 == v36 then
							v15.disconnectStuff({
								l_v61_0
							});
							l_v100_0();
							if v36 == v5 then
								for _, v177 in pairs(v3.list:GetChildren()) do
									if v177.ClassName == "Frame" then
										v177.healthbar.abilities.Visible = false;
									end;
								end;
							end;
						end;
					end);
					l_v62_0 = v33.ChildAdded:Connect(function(v178)
						if v178.Name == "escaped" then
							v15.disconnectStuff({
								l_v50_0, 
								l_v51_0, 
								l_v52_0, 
								l_v53_0, 
								l_v55_0, 
								l_v56_0, 
								l_v57_0, 
								l_v58_0, 
								l_v61_0, 
								l_v59_0, 
								l_v60_0, 
								l_v62_0, 
								nil
							});
							l_v100_0(true);
						end;
					end);
					l_v48_0 = v33.Destroying:Connect(function()
						l_v48_0:Disconnect();
						l_v48_0 = nil;
						if v17.Value == true then
							v47:Destroy();
							return;
						else
							l_v100_0(true, "deadState");
							return;
						end;
					end);
					l_v49_0 = v47.Destroying:Connect(function()
						l_v49_0:Disconnect();
						l_v49_0 = nil;
						if l_v48_0 ~= nil then
							l_v48_0:Disconnect();
							l_v48_0 = nil;
						end;
						v15.disconnectStuff({
							l_v50_0, 
							l_v51_0, 
							l_v52_0, 
							l_v53_0, 
							l_v55_0, 
							l_v56_0, 
							l_v57_0, 
							l_v58_0, 
							l_v61_0, 
							l_v59_0, 
							l_v60_0, 
							l_v62_0, 
							nil
						});
					end);
				end;
			end;
		end;
	end;

	v0.createEvasionBarForExistingHealthbar = function(healthbarFrame)
		if not healthbarFrame or not healthbarFrame:IsA("Frame") then return end
		if healthbarFrame:FindFirstChild("evasionBar") then return end

		local playerName = healthbarFrame.Name
		if playerName == "player" then
			playerName = game.Players.LocalPlayer.Name
		end

		local displayPlayers = game:GetService("ReplicatedStorage"):FindFirstChild("displayPlayers")
		local playerFolder = displayPlayers and displayPlayers:FindFirstChild(playerName)
		local evasionMeter = playerFolder and playerFolder:FindFirstChild("evasionMeter")
		if not evasionMeter then return end

		local l_bar_0 = healthbarFrame:FindFirstChild("bar")
		local l_background_0 = healthbarFrame:FindFirstChild("background")
		local l_health_1 = l_bar_0 and l_bar_0:FindFirstChild("health")
		local l_number_0 = healthbarFrame:FindFirstChild("number")
		local l_healthIcon_0 = healthbarFrame:FindFirstChild("healthIcon")

		buildEvasionBarUI(evasionMeter, healthbarFrame, l_bar_0, l_background_0, l_health_1, l_number_0, l_healthIcon_0)
	end
end;

return v0;