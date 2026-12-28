local v0 = {}
local cooldownListener = nil
v0.setShortcuts = function(v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11)
	
	v0.setDataTable = function()
        return {
            characterInfo = {
				tails = {
					"tailsGlide", "tailsArmCannon", 
                    nil, UDim2.new(-0.03, 0, 0, 0)
                }, 
                knuckles = {
                    "knucklesPunch", "knucklesBlock", 
                    nil, UDim2.new(-0.03, 0, -0.1, 0)
                }, 
                eggman = {
                    "eggmanTurret", "eggmanZapper", 
                    nil, UDim2.new(0, 0, -0.1, 0)
                }, 
                amy = {
                    "amyHammerAttack", "amyHammerSpin", 
                    "amyRoll", UDim2.new(-0.03, 0, 0, 0)
                }, 
                cream = {
                    "creamSpeedBoost", "creamOverheal", 
                    nil, UDim2.new(-0.03, 0, 0, 0)
                }, 
                sally = {
                    "sallyShield", "sallyShieldShare", 
                    nil, UDim2.new(-0.04, 0, -0.05, 0)
                }, 
                shadow = {
                    "shadowBoost", "shadowHomingAttack", 
                    nil, UDim2.new(-0.03, 0, 0.05, 0)
                }, 
                rouge = {
                    "rougeSlide", "rougeFlashbang", 
                    nil, UDim2.new(-0.04, 0, 0, 0)
                }, 
                metalsonic = {
                    "metalsonicGrapple", "metalsonicPush", 
                    nil, UDim2.new(-0.04, 0, 0.05, 0)
                }, 
                sonic = {
                     "sonicDropDash", "sonicPeelOut", 
                     nil, UDim2.new(-0.03, 0, 0, 0)
                }, 
                silver = {
                    "silverSpeedRadius", "silverOrb", 
                    nil, UDim2.new(-0.03, 0, -0.1, 0)
                }, 
                blaze = {
                    "blazeHeatWave", "blazeFireTornado", 
                    nil, UDim2.new(-0.03, 0, -0.1, 0)
                },
				vanilla = {
                    "vanillaGrab", nil, 
                    nil, UDim2.new(-0.03, 0, -0.1, 0)
                },
				fiona = {
                    nil, nil, 
                    nil, UDim2.new(-0.03, 0, -0.1, 0)
                },

				-- [DANTE PARTE 2 · S54] Iconos de cooldown de sus 2 habilidades en la
				-- barra de vida (posicion del indicador de persecucion por defecto).
				dante = {
                    "danteQuickSwing", "danteWingbeat", 
                    nil, UDim2.new(-0.03, 0, 0, 0)
                }
			},
			
			specialNames = {
				-- Outlaik
				{ "AmyRose_Dm0", "AmyRose Original", "amy" }, 

				-- GameRipper665
				{ "SonicTheHedgehog_Dm0",  "Sonic Original",  "sonic" },
				{ "...",  "Shady TH",  "shady" },
				{ "Galletita_rrellena",  "Sally acorn",  "sally acorn" },

				-- MajinBacon
				{ "wxaa_flire",  "Rouge The Bat",  "tester" },
				{ "BuildIntoMelstroy",  "MajinBacon",  "developer" },
				{ "...",  "MajinBacon",  "developer" },

				-- King Troy
				{ "...",  "Troy",  "developer" },
				{ "...",  "Troy",  "developer" },

				-- Lootboi
				{ "...",  "Lootboi",  "developer" },

				-- Hitfusion
				{ "....",  "Hitfusion",  "developer" },

				-- LocalOnex
				{ "...",  "Onex (Developer)",  "developer" },
				{ "...",  "OneX (Developer)",  "developer" },

				-- Nextix
				{ "NextixDev",  "2Tix (Meow meow)",  "developer" },

				-- other devs
				{ "...",  "Leopardi",  "developer" },
				{ "...",  "Devilish",  "developer" },
				{ "...",  "SoulKeeper",  "developer" },
				{ "...",  "Mothvomit",  "developer" },
				{ "...", "AYTHA-", "developer" },
				{ "...", "Tetoris-", "developer" },
				{ "...", "YacineTD-", "developer" },
				
				-- special
				{ "...", "Romeo", "special" },
				
				-- moderators
				{ "...", "Ashin", "moderator" },
				{ "...", "Sigma", "moderator" },
				{ "...", "suvi", "moderator" },
				{ "...", "Harv", "moderator" },
				{ "...", "AcousticOne", "moderator" },
				{ "...", "Expressly", "moderator" },
				{ "...", "Mal", "gamemod" },
				{ "...", "Dansheno", "moderator" },
				{ "...", "Soulkeeper", "moderator" },
				{ "...", "Timmy", "moderator" },
				{ "...", "Stardust", "moderator" },
				{ "...", "Koda", "moderator" },
				{ "...", "Mal", "moderator" },

				-- testers
				{ "...", "Devilish", "tester" },
				{ "...", "Yacine", "tester" },
				{ "...", "Soulpam", "tester" },
				{ "...", "Nextix", "tester" }, 
				{ "...", "Sobbe", "tester" }, 

				-- contributors
				{ "...", "Panther", "contributor"},
				{ "...", "Kadatonic", "contributor"},
				{ "...", "Doge", "contributor"},
				{ "...", "Stardust", "contributor"},
				{ "...", "SimitarchVO", "contributor"},
				{ "...", "ExpresslyVOs", "contributor"},
				{ "...", "Rujo", "contributor"},
				{ "...",  "AstraNova",  "contributor" },
				{ "...", "SBMB-", "contributor" },
				{ "...", "AUDI-666-", "contributor" },
				{ "...", "TCODCynda-", "contributor" },
				{ "...", "dayy-", "contributor" },
				{ "...", "Lazy-", "contributor" },
				{ "...", "Lock_Trap_[LT]", "contributor" },
				{ "...", "SimitarchVOs", "contributor" },
				{ "...", "VioShift", "tester" },
				{ "...", "Lay.", "tester" },

				-- studio
				{ "Player1", "P1", "developer" }, 
				{ "Player2", "P2", "developer" }, 
				{ "Player3", "P3", "developer" }, 
				{ "Player4", "P4", "developer" }, 
				{ "Player5", "P5", "developer" }, 
				{ "Player6", "P6", "developer" }, 
				{ "Player7", "P7", "developer" }, 
				{ "Player8", "P8", "developer" }, 
				{ "Player9", "P9", "developer" }, 
				{ "Player10", "P10", "developer" },

				-- VIPs
				{ "...", "Zeitholighto", "vip" },
				{ "...", "Armandog", "vip" },
				{ "...", "Alchemist", "vip" },
				{ "...", "Obsidian", "vip" },
				{ "...", "Dum", "vip" },
				{ "...", "Freezy", "vip" },
				{ "...", "MoonAlternative", "vip" },
				{ "...", "Jainix", "vip" },
				{ "...", "Verseto", "vip" },
				{ "...", "Daiky", "vip" },
				{ "...", "MovieRat", "vip" },
				{ "...", "BLOCKY LU", "vip" },
				{ "...", "Blissy", "vip" },
				{ "...", "Blaze_Tron", "vip" },
				{ "...", "Duncachi", "vip" },
				{ "...", "Samy_knucksTDR", "vip" },
				{ "...", "Finchh", "vip" },
				{ "...", "PlakiQuendo", "vip" },
				{ "...", "Somosfutboleros", "vip" },
				{ "...", "Team_Mint", "vip" },
				{ "...", "Yoonmie", "vip" },
                { "...", "YT_YourAverageNerd", "vip" },
                { "...", "L8hu", "vip" },
                { "...", "Andrew", "vip" },
                { "...", "Zeith", "vip" }
			} 
		}
	end
	
	v0.disconnectStuff = function(v12)
        for _, v14 in pairs(v12) do
            if v14 ~= nil then
                v14:Disconnect()
                v14 = nil
            end
        end
	end
	
	v0.checkHealthbarOwnership  = function(v15, v16, _, v18, v19, v20, v21)
        local l_player_0 = v9.player
        if v19 ~= nil then
            local l_username_0 = l_player_0:WaitForChild("healthbar"):WaitForChild("username")
            local l_showUsername_0 = v18:WaitForChild("showUsername")
            if v8.TouchEnabled then
                l_player_0.Position = UDim2.new(0.35, 0, 0.8, 0)
            end
            if l_showUsername_0.Value == true or v19 ~= v16.Name then
                l_username_0.Visible = true
                return l_player_0
            elseif l_showUsername_0.Value == false and v19 == v16.Name then
                l_username_0.Visible = false
                return l_player_0
            end
        elseif v9.list:FindFirstChild(v15.Name) == nil then
            l_player_0 = v9.template:Clone()
            l_player_0.Name = v15.Name
            l_player_0.Parent = v9.list
            if v20 == v21 then
                l_player_0.LayoutOrder = 99
                return l_player_0
            else
                l_player_0.LayoutOrder = 0
            end
		end
		
        return l_player_0
	end
	
	v0.modifyBackgroundStains = function(v25, v26, v27)
        for _, v29 in pairs(v25:GetChildren()) do
            if v29.ClassName == "Frame" and v29.Visible == true then
                for _, v31 in pairs(v29:GetChildren()) do
                    v31.ImageColor3 = v26
                    v31.ImageTransparency = v27
                end
            end
        end
	end
	
	v0.setHealthbarExtras = function(v32, _, v34, v35, v36, v37, v38, v39, v40, v41, v42, v43)
        v32.Text = v40.Name
        for _, v45 in pairs(v35:GetChildren()) do
            if v45.Name == v37.Name then
                local l_donor_0 = v36:FindFirstChild("donor")
                if l_donor_0 ~= nil then
                    for _, v48 in pairs(v32:GetChildren()) do
                        if v48.ClassName == "UIGradient" then
                            v48.Enabled = false
                        end
					end
					
                    l_donor_0:Clone().Parent = v32
                end
            end
		end
		
        for _, v50 in pairs(v41.specialNames) do
		if v32.Text == v50[1] then
			local v51 = true
			local pStatsFolder = v4:WaitForChild(v37.Name, 5)
			local l_adminSettings_0 = pStatsFolder and pStatsFolder:FindFirstChild("adminSettings")
			
			if l_adminSettings_0 ~= nil then
				local l_fakeUsername_0 = l_adminSettings_0:WaitForChild("fakeUsername", 3) -- [FIX] Timeout para no bloquear el hilo
				local v54 = nil
				if l_fakeUsername_0 and l_fakeUsername_0.Value ~= "" then
                        v51 = false
                        v32.Text = l_fakeUsername_0.Value
					end
					
                    local l_l_fakeUsername_0_0 = l_fakeUsername_0
                    v54 = l_fakeUsername_0:GetPropertyChangedSignal("Value"):Connect(function()
                        if l_l_fakeUsername_0_0.Value ~= "" then
                            v32.Text = l_l_fakeUsername_0_0.Value
                            local l_v36_FirstChild_0 = v36:FindFirstChild(v50[3])
                            if l_v36_FirstChild_0 ~= nil then
                                for _, v58 in pairs(v32:GetChildren()) do
                                    if v58.ClassName == "UIGradient" then
                                        v58.Enabled = false
                                        if v58.Name == "regular" then
                                            v58.Enabled = true
                                        end
                                    end
                                end
                                l_v36_FirstChild_0:Clone().Parent = v32
                                return
                            end
                        else
                            v32.Text = v50[2]
                            local l_v36_FirstChild_1 = v36:FindFirstChild(v50[3])
                            if l_v36_FirstChild_1 ~= nil then
                                for _, v61 in pairs(v32:GetChildren()) do
                                    if v61.ClassName == "UIGradient" then
                                        v61.Enabled = false
                                    end
                                end
                                l_v36_FirstChild_1:Clone().Parent = v32
                            end
                        end
                    end)
				end
				
                if v51 == true then
					v32.Text = v50[2]
					
                    local l_v36_FirstChild_2 = v36:FindFirstChild(v50[3])
                    if l_v36_FirstChild_2 ~= nil then
                        for _, v64 in pairs(v32:GetChildren()) do
                            if v64.ClassName == "UIGradient" then
                                v64.Enabled = false
                            end
                        end
                        l_v36_FirstChild_2:Clone().Parent = v32
                    end
                end
            end
		end
		
        if v2.Value ~= "" and v2.Value == "teamVsTeam" then
            local v65 = workspace:WaitForChild(v40.Name)
            if v42 ~= v43 then
                local v66 = v36.enemy:Clone()
                for _, v68 in pairs(v32:GetChildren()) do
                    if v68.ClassName == "UIGradient" then
                        v68:Destroy()
                    end
                end
                v66.Parent = v32
                v39.Size = UDim2.new(0.2, 0, 0.05, 0)
            elseif v65 ~= v1 then
                v39.Size = UDim2.new(0.22, 0, 0.1, 0)
            end
		end
		
        local v69 = nil
        for v70, v71 in pairs(v3:GetPlayers()) do
            if v71 == v37 then
                v69 = v70
            end
		end
		
		v34.Image = "rbxassetid://" .. tostring(v10.requestAsset("characterIcons", v38, 1));  -- this
        local resultSize = v10.requestAsset("characterIconStats", v38, 1)
        if typeof(resultSize) == "UDim2" then
            v34.Size = resultSize
        end

        local resultPosition = v10.requestAsset("characterIconStats", v38, 2)
        if typeof(resultPosition) == "UDim2" then
            v34.Position = resultPosition
        end
	end
	
	v0.shakeHealthbar = function(v72, v73, v74, v75)
        if v72:GetAttribute("shaking") ~= true then
            local v76 = nil
            local v77 = nil
            local v78 = false
            local v79 = 0
            local v80 = UDim2.new(0, 0, 0, 0)
            v72:SetAttribute("shaking", true)
            do
                local l_v76_0, l_v77_0, l_v78_0, l_v79_0 = v76, v77, v78, v79
                l_v76_0 = v5.RenderStepped:Connect(function()
                    if l_v78_0 == false then
                        l_v78_0 = true
                        if v73 == "infinite" or l_v79_0 < v73 then
                            local v85 = math.random(0, v74) / 100
                            local v86 = math.random(0, v75) / 100
                            v72.Position = v80 + UDim2.new(v85, 0, v86, 0)
                            if v73 ~= "infinite" then
                                l_v79_0 = l_v79_0 + 1
                            end
                        elseif v73 <= l_v79_0 then
                            v72:SetAttribute("cancelShake", true)
                        end
                        task.wait(0.01)
                        l_v78_0 = false
                    end
                end)
                l_v77_0 = v72:GetAttributeChangedSignal("cancelShake"):Connect(function()
                    if v72:GetAttribute("cancelShake") == true then
                        l_v77_0:Disconnect()
                        l_v77_0 = nil
                        if l_v76_0 ~= nil then
                            l_v76_0:Disconnect()
                            l_v76_0 = nil
                        end
                        v72:SetAttribute("cancelShake", false)
                        v72:SetAttribute("shaking", false)
                        v72.Position = v80
                    end
                end)
            end
        end
	end
	
v0.setAbilityIndicators = function(v87, v88, v89, v90, v91, v92, v93, v94)
        if not v7:HasTag(v87, "exe") and not v7:HasTag(v88, "exe") and v87 ~= v88 and (v2.Value ~= "teamVsTeam" or v93 == v94) then
            local v95 = nil
			local v96 = nil
			
            for _, v98 in pairs(v90:GetChildren()) do
                if v98.ClassName == "ImageLabel" then
                    if v98:GetAttribute("mainAbility") ~= nil then
                        v95 = v98
                    elseif v98:GetAttribute("secondaryAbility") ~= nil then
                        v96 = v98
                    end
                end
			end
			
            v90.Visible = true
            
            -- [FIX CRÍTICO] Verificación de tipos y existencia para evitar crash con Shady/Tags retrasados
            if not v89 or type(v92.characterInfo[v89]) ~= "table" then
                if v95 then v95.Image = "" end
                if v96 then v96.Image = "" end
                
                -- Esperar a que el personaje reciba sus tags si aún no los tiene
                local retryConn
                retryConn = v7:GetInstanceAddedSignal("morphed"):Connect(function(char)
                    if char == v87 then
                        retryConn:Disconnect()
                        local newCharName = v10.findCurrentCharacter(v87, v7)
                        if newCharName and type(v92.characterInfo[newCharName]) == "table" then
                            local mIcon = v10.requestAsset("abilityIcons", v92.characterInfo[newCharName][1])
                            if v95 and (type(mIcon) == "number" or type(mIcon) == "string") then
                                v95.Image = "rbxassetid://" .. mIcon
                                v95.Name = v92.characterInfo[newCharName][1] or "Ability1"
                            end
                            local sIcon = v10.requestAsset("abilityIcons", v92.characterInfo[newCharName][2])
                            if v96 and (type(sIcon) == "number" or type(sIcon) == "string") then
                                v96.Image = "rbxassetid://" .. sIcon
                                v96.Name = v92.characterInfo[newCharName][2] or "Ability2"
                            end
                        end
                    end
                end)
            else
                local mainIconId = v10.requestAsset("abilityIcons", v92.characterInfo[v89][1])
                if type(mainIconId) == "number" or type(mainIconId) == "string" then
                    v95.Image = "rbxassetid://" .. mainIconId
                    v95.Name = v92.characterInfo[v89][1] or "Ability1"
                else
                    v95.Image = "" 
                end

                local secIconId = v10.requestAsset("abilityIcons", v92.characterInfo[v89][2])
                if type(secIconId) == "number" or type(secIconId) == "string" then
                    v96.Image = "rbxassetid://" .. secIconId
                    v96.Name = v92.characterInfo[v89][2] or "Ability2"
                else
                    v96.Image = ""
                end
            end
			do
				local l_v95_0, l_v96_0 = v95, v96;
				if v89 == "amy" then
					local l_hammerMain_0 = v87:WaitForChild("arm1"):WaitForChild("hammer"):WaitForChild("hammerMain");
					local v103 = nil;
					local v104 = nil;
					v103 = l_hammerMain_0:GetPropertyChangedSignal("Transparency"):Connect(function() 
						if l_hammerMain_0.Transparency == 1 then
							l_v96_0.Image = "rbxassetid://" .. v10.requestAsset("abilityIcons", v92.characterInfo[v89][3]);
							l_v96_0.Name = v92.characterInfo[v89][3];
							l_v95_0.Visible = false;
							return;
						else
							l_v96_0.Image = "rbxassetid://" .. v10.requestAsset("abilityIcons", v92.characterInfo[v89][2]);
							l_v96_0.Name = v92.characterInfo[v89][2];
							l_v95_0.Visible = true;
							return;
						end;
					end);
					do
						local l_v103_0, l_v104_0 = v103, v104;
						l_v104_0 = v87.Destroying:Connect(function() 
							l_v104_0:Disconnect();
							l_v104_0 = nil;
							l_v103_0:Disconnect();
							l_v103_0 = nil;
						end);
					end;
				end;
                
                -- [FIX] Limpieza de conexión previa del Cooldown Listener
                if cooldownListener then
                    cooldownListener:Disconnect()
                    cooldownListener = nil
                end

                local v107 = nil
				local v108 = nil
                
                -- [FIX] Asignar nueva conexión a la variable externa
                cooldownListener = v11.OnClientEvent:Connect(function(v109, v110)
					-- [CRITICAL FIX] Validar que ambos sean strings o números válidos antes de concatenar
					if type(v89) ~= "string" or type(v110) ~= "string" then 
						-- warn("[Healthbars]: Datos inválidos recibidos en cooldown listener. Ignorando.") 
						return 
					end
					
                    local v111 = v89 .. v110
                    if v90:FindFirstChild(v111) then
                        local v112 = v90[v111]
                        if v109 == Color3.fromRGB(255, 0, 0) then
                            v112.glow.Visible = true
                        else
                            v112.glow.Visible = false
                            if v107 ~= nil then
                                v107:Cancel()
                                v107 = nil
                            end
						end
						
						v112.ImageColor3 = v109
						
                        if v91:FindFirstChild(v111 .. "Cooldown") then
                            local l_v91_FirstChild_0 = v91:FindFirstChild(v111 .. "Cooldown")
                            if v109 == Color3.fromRGB(255, 0, 0) then
                                v108 = TweenInfo.new(l_v91_FirstChild_0.Value, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
                                v107 = v6:Create(v90[v111], v108, {
                                    ImageColor3 = Color3.fromRGB(255, 255, 255)
                                })
                                v107:Play()
                            end
                        end
                    end
                end)
            end
        end
    end
end



return v0