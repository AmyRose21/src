-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local selection = {}

--TODO: Some testing

selection.setSelectionScreen --[[ Line: 3 ]] --[[ Name: setSelectionScreen ]] = function(  
	statsFolder: Configuration, 
	displayStats: Configuration,
	currentCamera: Camera, 
	character: Model, 
	humanoid: Humanoid, 
	Debris: Debris, 
	RunService: RunService, 
	TweenService: TweenService, 
	ContextActionService: ContextActionService, 
	CollectionService: CollectionService, 
	selectionHud, 
	v12, 
	v13, 
	v14, 
	currentMap, 
	regularSoundEffects, 
	replication, 
	morphs,
	_, 
	v20,
	v21,
	v22, 
	v23,
	v24, 
	v25, 
	v26, 
	v27,
	v28
)  
	local cameraLoop = require(script.cameraLoop)
	
	local l_screen_0 = selectionHud.screen
	
	local l_binds_0 = l_screen_0.binds
	
	local l_floor_0 = v27:WaitForChild("floor")
	
	local l_floor_1 = l_floor_0:WaitForChild("floor")
	
	local l_controller_0 = l_floor_0:WaitForChild("controller") 
	local v35 = v12.createAnimation(104463609909799, l_controller_0)
	
	local l_next_0 = l_binds_0.next
	
	local l_previous_0 = l_binds_0.previous
	
	local l_select_0 = l_binds_0.select
	
	local l_transition_0 = selectionHud.transition
	
	local l_screenList_0 = l_screen_0.screenList
	
	local l_buttons_0 = l_screen_0.buttons
	
	local l_static_0 = l_screen_0.static
	
	local l_timer_0 = l_screen_0.timer
	
	local l_parallax_0 = l_screen_0.parallax
	
	local l_gamemode_0 = l_screen_0.gamemode
	
	local l_next_1 = l_buttons_0.next
	
	local l_previous_1 = l_buttons_0.previous
	
	local l_select_1 = l_buttons_0.select
	
	local v49 = false
	
	local v50 = false -- Debounce variable
	
	local v51 = 1
	
	local v52 = TweenInfo.new(2, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
	
	local v53 = TweenInfo.new(0.05, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, true, 0)
	
	local v54 = TweenInfo.new(20, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
	
	local v55 = TweenInfo.new(2.5, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
	
	local v56 = nil
	
	local v57 = TweenService:Create(l_parallax_0, v54, { Position = UDim2.new(-1, 0, 0, 0) })
	
	local v58 = TweenService:Create(l_next_1, v53, { Position = UDim2.new(0.611, 0, 0.791, 0) })
	
	local v59 = TweenService:Create(l_previous_1, v53, { Position = UDim2.new(0.33, 0, 0.791, 0) })
	
	local v60 = v12.requestAsset("characters", "names")
	
	local v61 = v12.requestAsset("characters", "survivors")
	
	local v62 = v12.requestAsset("characters", "exes")
	
	local v63 = {}
	
	local v64 = nil
	
	local v65 = {
		sonicexe = "rbxassetid://" .. 4809228552, 
		
		kolossos = "rbxassetid://" .. 4763265782, 
		
		tailsdoll = "rbxassetid://" .. 87477214022530
	}
	
	local v66 = {
		4388380516, 
		
		4388381112, 
		
		4388381606, 
		
		4388382104, 
		
		4388382493, 
		
		4388382958, 
		
		4388383410, 
		
		4388383891
	}
	
	local v67 = {
		sonicexe = 4, 
		
		kolossos = 5, 
		
		tailsdoll = 4, 
		
		tails = 3.7, 
		
		knuckles = 4, 
		
		eggman = 5, 
		
		amy = 4, 
		
		amyrosefrontier = 4,
		
		cream = 3.7, 
		
		sally = 4, 
		
		shadow = 4, 
		
		rouge = 4, 
		
		metalsonic = 4, 
		
		silver = 4, 
		
		blaze = 4,
		
		sonic = 4,       -- Altura estándar
		
		vanilla = 5,    -- Misma altura pequeña que Cream y Tails
		
		fiona = 4,       -- Misma altura que Rouge
		
		maria = 4,       -- Misma altura que Amy
		
		whisper = 4,       -- Misma altura que Silver
		
		tangle = 4,       -- Misma altura que Silver

		amyspectr = 4,       -- Misma altura que Amy

		sallyspect = 4,       -- Misma altura que Sally

		lilac = 4,       -- [FIX SESION 12] faltaba: sin entrada, setSelectionDummy crashea (Vector3.new(0, nil, 0))

		dante = 5        -- [NUEVO: PURSUITCORE] altura del dummy de Dante en el escenario (humanoide R15; ajustable)
	}

	-- [SESION 20 — MUNDO B] Alturas del resto del mundo B desde el registro
	-- central pursuitWorld (selection.dummyHeight por personaje). Sin el
	-- modulo o sin entrada: dummyHeight = 5 (default mundo B, humanoide R15).
	do
		local okw, worldModule = pcall(function()
			-- [SESION 20b] ReplicatedStorage primero: ServerScriptService no se
			-- replica al cliente. El host auto-publica pursuitWorld a RS al arrancar.
			local rs = game:GetService("ReplicatedStorage")
			local w = rs:FindFirstChild("pursuitWorld")
			if w and w:IsA("ModuleScript") then return require(w) end
			local sss = game:GetService("ServerScriptService")
			local gameFolder = sss:FindFirstChild("game")
			if not gameFolder then return nil end
			local misc = gameFolder:FindFirstChild("misc")
			if not misc then return nil end
			local bridgeFolder = misc:FindFirstChild("pursuitBridge")
			if bridgeFolder and bridgeFolder:IsA("Folder") then
				local w2 = bridgeFolder:FindFirstChild("pursuitWorld")
				if w2 and w2:IsA("ModuleScript") then return require(w2) end
			end
			return nil
		end)
		if okw and type(worldModule) == "table" and worldModule.REGISTRY then
			for name, entry in pairs(worldModule.REGISTRY) do
				if v67[name] == nil then
					local sel = (type(entry) == "table" and entry.selection) or nil
					v67[name] = (sel and sel.dummyHeight) or 5
				end
			end
		end
	end
	
	local v68 = nil
	
	local v69 = nil
	
	local diedConnection = nil
	
	local v71 = nil
	
	local v72 = nil
	
	local v73 = nil
	
	local v74 = nil
	
	local v75 = nil
	
	local v76 = nil
	
	local v77 = nil
	
	local v78 = nil
	
	local characterAddedConn = nil
	local characterRemovedConn = nil
	
	local function makeSelectionTimerWork() --[[ Line: 182 ]] --[[ Name: makeSelectionTimerWork ]] 
		---
		--
		
		local v79 = nil
		
		v79 = v22:GetPropertyChangedSignal("Value"):Connect(function() --[[ Line: 188 ]] 
			l_timer_0.Text = v22.Value
			l_timer_0.shadow.Text = v22.Value
			if v22.Value <= 5 and selectionHud.Visible == true then
				regularSoundEffects.countdown:Play()
				l_timer_0.shadow.TextColor3 = Color3.fromRGB(255, 0, 0)
				return
			else
				if l_timer_0.shadow.Text ~= Color3.fromRGB(255, 255, 255) then
					l_timer_0.shadow.TextColor3 = Color3.fromRGB(255, 255, 255)
				end
				return
			end
		end)
		l_timer_0.Text = v22.Value
		l_timer_0.shadow.Text = v22.Value
	end
	local function disconnectStuff(v81) --[[ Line: 219 ]] --[[ Name: disconnectStuff ]]
		for _, v83 in pairs(v81) do
			if v83 ~= nil then
				v83:Disconnect()
				v83 = nil
			end
		end
	end
	local function setSelectionDummy(v85) --[[ Line: 236 ]] --[[ Name: setSelectionDummy ]]
		-- upvalues: v60 (copy), CollectionService (copy), v27 (copy), v28 (copy), v20 (copy), displayStats (copy), character (copy), v67 (copy), v63 (copy), v12 (copy), v23 (copy), TweenService (copy), v55 (copy), regularSoundEffects (copy), currentMap (copy), Debris (copy), v22 (copy)
		for _, v87 in pairs(v60) do
			if CollectionService:HasTag(v85, v87) then
				local l_positions_0 = v27:WaitForChild("positions")
				local l_survivors_0 = l_positions_0:WaitForChild("survivors")
				local l_exes_0 = l_positions_0:WaitForChild("exes")
				local v91 = v28:WaitForChild(v87 .. " dummy"):Clone()
				local l_HumanoidRootPart_0 = v91:WaitForChild("HumanoidRootPart")
				local l_controller_1 = v91:WaitForChild("controller")
				local v94 = "player" .. #CollectionService:GetTagged("alive")
				local v95 = v20:WaitForChild("selectionDummyTag"):Clone()
				local l_username_0 = v95.username
				local l_Name_0 = v85.Name
				local v98 = nil
				local v99 = CollectionService:HasTag(v85, "team1") and "team1" or CollectionService:HasTag(v85, "team2") and "team2" or nil
				local l_l_survivors_0_0 = l_survivors_0
				local v101 = nil
				local v102 = nil
				local v103 = nil
				local v104 = nil
				local v105 = nil
				local l_v2_FirstChild_0 = displayStats:FindFirstChild(v85.Name)
				if l_v2_FirstChild_0 ~= nil then
					local l_adminSettings_0 = l_v2_FirstChild_0:FindFirstChild("adminSettings")
					if l_adminSettings_0 ~= nil then
						local l_fakeUsername_0 = l_adminSettings_0:WaitForChild("fakeUsername")
						if l_fakeUsername_0.Value ~= "" then
							l_Name_0 = l_fakeUsername_0.Value
						end
					end
				end
				l_username_0.Text = l_Name_0
				v95.Parent = l_HumanoidRootPart_0
				if CollectionService:HasTag(v85, "exe") and v99 == nil then
					l_l_survivors_0_0 = l_exes_0
					v95.StudsOffset = Vector3.new(0, 5.5, 0, 0)
					v95.MaxDistance = 90
					l_username_0.TextColor3 = Color3.fromRGB(0, 0, 0)
					l_username_0.stroke.Color = Color3.fromRGB(255, 0, 0)
					if #CollectionService:GetTagged("exe") == 1 then
						v94 = not CollectionService:HasTag(character, "team1") and CollectionService:HasTag(character, "team2") and "team2Exe1" or "exe" .. 1
					else
						local v109 = 1
						local v110 = false
						for _ = #l_exes_0:GetChildren(), 0, -1 do
							if v110 == false and l_exes_0:FindFirstChild("doubleTroubleExe" .. v109) then
								local v112 = l_exes_0["doubleTroubleExe" .. v109]
								if v112:FindFirstChildOfClass("Model") == nil then
									v110 = true
									v94 = v112.Name
								end
							end
							v109 = v109 + 1
						end
					end
					--
					if l_exes_0[v94] and v67[v87] and l_exes_0[v94].CFrame then -- // Should be gud :3
						v98 = l_exes_0[v94].CFrame + Vector3.new(0, v67[v87], 0)
					end
				elseif not CollectionService:HasTag(v85, "exe") or CollectionService:HasTag(v85, "exe") and v99 ~= nil then
					local v113 = 1
					local v114 = false
					if v99 == nil then
						for _ = #l_survivors_0:GetChildren(), 0, -1 do
							if v114 == false and l_survivors_0:FindFirstChild("player" .. v113) then
								local v116 = l_survivors_0["player" .. v113]
								if v116:FindFirstChildOfClass("Model") == nil then
									v114 = true
									v94 = v116.Name
								end
							end
							v113 = v113 + 1
						end
					else
						for _ = #l_survivors_0:GetChildren(), 0, -1 do
							if v114 == false and l_survivors_0:FindFirstChild(v99 .. "Player" .. v113) then
								local v118 = l_survivors_0[v99 .. "Player" .. v113]
								if v118:FindFirstChildOfClass("Model") == nil then
									v114 = true
									v94 = v118.Name
								end
							end
							v113 = v113 + 1
						end
					end
					v98 = l_survivors_0[v94].CFrame - l_survivors_0[v94].CFrame.LookVector * 65 + Vector3.new(0, v67[v87], 0)
				end
				table.insert(v63, v91)
				v91:PivotTo(v98)
				v91.Parent = l_l_survivors_0_0[v94]
				local animTarget = v87
				if animTarget == "amyspectr" then animTarget = "amy" end
				if animTarget == "sallyspect" then animTarget = "sally" end
				local v119 = v12.requestAsset("animations", v87)
				local v120 = v12.createAnimation(v119.idle[1], l_controller_1)
				local v121 = v12.createAnimation(v119.walk[1], l_controller_1)
				local v122 = v12.createAnimation(v119.run[1], l_controller_1)
				local v123 = nil
				if CollectionService:HasTag(v85, "amy") then
					v123 = v12.createAnimation(76475406641975, l_controller_1)
				end
				v120:Play()
				if v123 ~= nil then
					v123:Play()
				end
				if CollectionService:HasTag(v85, "exe") and v99 == nil then
					if v23.Value ~= "teamVsTeam" then
						v121:Play(0.2, nil, 1.2)
					end
				else
					v122:Play(0.2, nil, 1.2)
					v101 = TweenService:Create(l_HumanoidRootPart_0, v55, {
						CFrame = l_l_survivors_0_0[v94].CFrame + Vector3.new(0, v67[v87], 0)
					})
					v101:Play()
				end
				do
					local l_v101_0, l_v102_0, l_v103_0, l_v104_0, l_v105_0 = v101, v102, v103, v104, v105
					if l_v101_0 ~= nil then
						l_v102_0 = l_v101_0.Changed:Connect(function() --[[ Line: 502 ]]
							-- upvalues: l_v101_0 (ref), l_v102_0 (ref), v122 (copy), v99 (copy), v121 (copy)
							if l_v101_0.PlaybackState == Enum.PlaybackState.Cancelled or Enum.PlaybackState.Completed then
								l_v102_0:Disconnect()
								l_v102_0 = nil
								v122:Stop(0.2)
								if v99 == nil then
									v121:Play(0.2, nil, 1.2)
								end
							end
						end)
					end
					l_v103_0 = CollectionService:GetInstanceRemovedSignal("morphed"):Connect(function(v129) --[[ Line: 525 ]]
						-- upvalues: v85 (copy), l_v103_0 (ref), regularSoundEffects (ref), v20 (ref), v91 (copy), currentMap (ref), Debris (ref)
						if v129 == v85 then
							l_v103_0:Disconnect()
							l_v103_0 = nil
							regularSoundEffects.left:Play()
							local v130 = v20:WaitForChild("leftParticles"):Clone()
							v130.CFrame = v91.PrimaryPart.CFrame
							v130.Parent = currentMap
							v130.left:Emit(25)
							Debris:AddItem(v130, 15)
							v91:Destroy()
						end
					end)
					l_v104_0 = v22:GetPropertyChangedSignal("Value"):Connect(function() --[[ Line: 558 ]]
						-- upvalues: v23 (ref), v22 (ref), CollectionService (ref), v85 (copy), v122 (copy), TweenService (ref), l_HumanoidRootPart_0 (copy), v55 (ref), v121 (copy)
						if v23.Value ~= "teamVsTeam" and v22.Value <= 0 then
							if CollectionService:HasTag(v85, "exe") then
								if CollectionService:HasTag(v85, "sonicexe") then
									v122:Play(0.1, nil, 3)
								else
									v122:Play(0.1, nil, 2.3)
								end
								TweenService:Create(l_HumanoidRootPart_0, v55, {
									CFrame = l_HumanoidRootPart_0.CFrame + l_HumanoidRootPart_0.CFrame.LookVector * 90
								}):Play()
							else
								v122:Play(0.1, nil, 1.2)
								TweenService:Create(l_HumanoidRootPart_0, v55, {
									CFrame = l_HumanoidRootPart_0.CFrame + l_HumanoidRootPart_0.CFrame.LookVector * 60
								}):Play()
							end
							v121:Stop(0.1)
						end
					end)
					l_v105_0 = v91.Destroying:Connect(function() --[[ Line: 600 ]]
						-- upvalues: l_v105_0 (ref), l_v102_0 (ref), l_v103_0 (ref), l_v104_0 (ref)
						l_v105_0:Disconnect()
						l_v105_0 = nil
						if l_v102_0 ~= nil then
							l_v102_0:Disconnect()
							l_v102_0 = nil
						end
						if l_v103_0 ~= nil then
							l_v103_0:Disconnect()
							l_v103_0 = nil
						end
						l_v104_0:Disconnect()
						l_v104_0 = nil
					end)
				end
			end
		end
	end
	local function checkCharacterStatus() --[[ Line: 636 ]] --[[ Name: checkCharacterStatus ]]
		-- upvalues: CollectionService (copy), v64 (ref), v51 (ref), l_select_1 (copy)
		if #CollectionService:GetTagged(v64[v51]) > 0 then
			l_select_1.locked.Visible = true
			return
		else
			l_select_1.locked.Visible = false
			return
		end
    end
    
	local function setSelectionCharacter(v133, v134)
		-- [FIX PRIORITY] Usamos pcall para asegurar que v50 (debounce) se libere si hay error
		local success, err = pcall(function()
			if (v133 == "next" or v133 == "previous" or v133 == "default") and v134 == Enum.UserInputState.Begin and v50 == false then
				v50 = true

				if characterAddedConn then characterAddedConn:Disconnect(); characterAddedConn = nil end
				if characterRemovedConn then characterRemovedConn:Disconnect(); characterRemovedConn = nil end

				if v133 == "next" or v133 == "previous" then
					if (v133 == "next" and l_next_1.Visible == true or v133 == "previous" and l_previous_1.Visible == true) and l_buttons_0.Visible == true then
						regularSoundEffects.buttonClick:Play()
					end
					if v133 == "next" then
						v58:Play()
					else
						v59:Play()
					end
				end
				if v133 == "next" then
					v51 = v51 + 1
				elseif v133 == "previous" then
					v51 = v51 - 1
				end
				
				v51 = math.clamp(v51, 1, #v64)

				if v51 == 1 then
					l_previous_1.Visible = false
				else
					l_previous_1.Visible = true
				end
				if v51 == #v64 then
					l_next_1.Visible = false
				else
					l_next_1.Visible = true
				end
				l_select_1.Text = string.upper(v64[v51])
				l_select_1.shadow.Text = string.upper(v64[v51])
				
				characterAddedConn = CollectionService:GetInstanceAddedSignal(v64[v51]):Connect(checkCharacterStatus)
				characterRemovedConn = CollectionService:GetInstanceRemovedSignal(v64[v51]):Connect(checkCharacterStatus)
				
				checkCharacterStatus()
				
				task.delay(0.1, function()
					v50 = false
				end)
			end
		end)

		-- Fallback de seguridad: Si hubo error, liberar debounce
		if not success then
			warn("[SELECTION ERROR]:", err)
			v50 = false
		end
    end
    
	local function setButtonFeedback(v143) --[[ Line: 779 ]] --[[ Name: setButtonFeedback ]]
		local v144 = nil
		local v145 = nil
		local v146 = false
		v144 = v143.MouseEnter:Connect(function() --[[ Line: 790 ]]
			-- upvalues: v146 (ref), v143 (copy)
			if v146 == false then
				v146 = true
				v143.shadow.TextColor3 = Color3.fromRGB(255, 255, 0)
			end
		end)
		v145 = v143.MouseLeave:Connect(function() --[[ Line: 801 ]]
			-- upvalues: v146 (ref), v143 (copy)
			if v146 == true then
				v146 = false
				v143.shadow.TextColor3 = Color3.fromRGB(255, 255, 255)
			end
		end)
	end
	local function selectCharacter(v148, v149) --[[ Line: 813 ]] --[[ Name: selectCharacter ]]
		-- upvalues: CollectionService (copy), character (copy), l_select_1 (copy), l_buttons_0 (copy), l_binds_0 (copy), morphs (copy)
		if v148 == "select" and v149 == Enum.UserInputState.Begin and not CollectionService:HasTag(character, "morphed") then
			if #CollectionService:GetTagged(string.lower(l_select_1.Text)) <= 0 then
				l_buttons_0.Visible = false
				l_binds_0.Visible = false
				morphs:FireServer(string.lower(l_select_1.Text))
				return
			end
		end
	end 
	
	selection.setSelectionScreenState = function() --[[ Line: 837 ]] --[[ Name: setSelectionScreenState ]]
		
		ContextActionService:UnbindAction("next")
		ContextActionService:UnbindAction("previous")
		ContextActionService:UnbindAction("select")

		for _, v152 in pairs(v63) do
			v152:Destroy()
		end
		
		table.clear(v63)
		
		if l_screen_0.Visible == true then 
			if statsFolder:GetAttribute("currentActiveDevice") ~= "mobile" then
				l_binds_0.Visible = true
				
				if statsFolder:GetAttribute("currentActiveDevice") == "computer" then
					l_next_0.bind.Image = "rbxassetid://" .. v12.requestAsset("bindIcons", "D")
					l_previous_0.bind.Image = "rbxassetid://" .. v12.requestAsset("bindIcons", "A")
					l_select_0.bind.Image = "rbxassetid://" .. v12.requestAsset("bindIcons", "space")
					l_select_0.bind.Size = UDim2.new(0.46, 0, 1, 0)
					l_select_0.bind.Position = UDim2.new(1.077, 0, 0, 0)
				elseif statsFolder:GetAttribute("currentActiveDevice") == "xbox" then
					l_next_0.bind.Image = "rbxassetid://" .. v12.requestAsset("bindIcons", "ButtonRT")
					l_previous_0.bind.Image = "rbxassetid://" .. v12.requestAsset("bindIcons", "ButtonLT")
					l_select_0.bind.Image = "rbxassetid://" .. v12.requestAsset("bindIcons", "ButtonX")
				elseif statsFolder:GetAttribute("currentActiveDevice") == "playstation" then
					l_next_0.bind.Image = "rbxassetid://" .. v12.requestAsset("bindIcons", "ButtonR2")
					l_previous_0.bind.Image = "rbxassetid://" .. v12.requestAsset("bindIcons", "ButtonL2")
					l_select_0.bind.Image = "rbxassetid://" .. v12.requestAsset("bindIcons", "ButtonSquare")
				end
			end
			
			
			-- para ajustar el movimiento del piso de la seleccion.
			if v23.Value ~= "teamVsTeam" then 
				v35:Stop()
			
				v35:Play(0, nil, 0.3)
				
				v35.TimePosition = 30
				
			end
			
			local l_Folder_0 = currentMap:FindFirstChildOfClass("Folder")
			local success, v154 = pcall(function()
				return v21[l_Folder_0.Name]:Clone()
			end)
			
			if success then
				v154.Parent = v27.props
				for _, v156 in pairs(v154:GetChildren()) do
					if v156.ClassName == "Folder" then
						for _, v158 in pairs(v156:GetChildren()) do
							if v158.ClassName == "Model" then
								local l_WeldConstraint_0 = Instance.new("WeldConstraint")
								l_WeldConstraint_0.Part0 = v158.PrimaryPart
								l_WeldConstraint_0.Part1 = l_floor_1
								l_WeldConstraint_0.Parent = v158
							elseif v158.ClassName == "Part" or v158.ClassName == "MeshPart" then
								local l_WeldConstraint_1 = Instance.new("WeldConstraint")
								l_WeldConstraint_1.Part0 = v158
								l_WeldConstraint_1.Part1 = l_floor_1
								l_WeldConstraint_1.Parent = v158
							end
						end
					elseif v156.ClassName == "Model" then
						local l_WeldConstraint_2 = Instance.new("WeldConstraint")
						l_WeldConstraint_2.Part0 = v156.PrimaryPart
						l_WeldConstraint_2.Part1 = l_floor_1
						l_WeldConstraint_2.Parent = v156
					elseif v156.ClassName == "Part" or v156.ClassName == "MeshPart" then
						local l_WeldConstraint_3 = Instance.new("WeldConstraint")
						l_WeldConstraint_3.Part0 = v156
						l_WeldConstraint_3.Part1 = l_floor_1
						l_WeldConstraint_3.Parent = v156
					end
				end
				if l_Folder_0.Name == "hill" then
					l_floor_1.Color = Color3.fromRGB(226, 155, 64)
					l_floor_1.Material = Enum.Material.Grass
					l_floor_1.MaterialVariant = "blankGhzGrass"
				elseif l_Folder_0.Name == "you can't run" then
					l_floor_1.Color = Color3.fromRGB(248, 248, 248)
					l_floor_1.Material = Enum.Material.DiamondPlate
					l_floor_1.MaterialVariant = "metalFloor"
				elseif l_Folder_0.Name == "hide and seek" then
					l_floor_1.Color = Color3.fromRGB(130, 130, 42)
					l_floor_1.Material = Enum.Material.Grass
					l_floor_1.MaterialVariant = "grass"
				elseif l_Folder_0.Name == "hide and seek act 2" then
					l_floor_1.Color = Color3.fromRGB(91, 93, 105)
					l_floor_1.Material = Enum.Material.Cobblestone
					l_floor_1.MaterialVariant = "stone"
				elseif l_Folder_0.Name == "..." then
					l_floor_1.Color = Color3.fromRGB(163, 162, 165)
					l_floor_1.Material = Enum.Material.Marble
					l_floor_1.MaterialVariant = "tileFloor"
				elseif l_Folder_0.Name == "base" then
					l_floor_1.Color = Color3.fromRGB(248, 248, 248)
					l_floor_1.Material = Enum.Material.Metal
					l_floor_1.MaterialVariant = "metalGrid"
				elseif l_Folder_0.Name == "kind and fair" then
					l_floor_1.Color = Color3.fromRGB(177, 167, 255)
					l_floor_1.Material = Enum.Material.Pavement
					l_floor_1.MaterialVariant = ""
				elseif l_Folder_0.Name == "not perfect" then
					l_floor_1.Color = Color3.fromRGB(255, 102, 204)
					l_floor_1.Material = Enum.Material.Metal
					l_floor_1.MaterialVariant = "metalBlock"
				end
			end
			
			v13.createStatic("selectionStaticTransition", Color3.fromRGB(150, 0, 0), 0, nil, 2)
			task.delay(0.25, function() --[[ Line: 1048 ]]
				-- upvalues: v13 (ref)
				v13.removeStatic("selectionStaticTransition")
			end)
			v75 = l_select_1.MouseButton1Click:Connect(function() --[[ Line: 1054 ]]
				-- upvalues: selectCharacter (ref)
				selectCharacter("select", Enum.UserInputState.Begin)
			end)
			
			-- [FIX PRIORITY] Usamos una prioridad ALTA (3000) para anular los controles de movimiento
			ContextActionService:BindActionAtPriority("select", selectCharacter, false, 3000, Enum.KeyCode.Space, Enum.KeyCode.ButtonX)
			
			v68 = v57.Changed:Connect(function() --[[ Line: 1063 ]]
				-- upvalues: v57 (ref), l_parallax_0 (ref)
				if v57.PlaybackState == Enum.PlaybackState.Completed then
					l_parallax_0.Position = UDim2.new(0, 0, 0, 0)
					v57:Play()
				end
			end)
			l_parallax_0.Position = UDim2.new(0, 0, 0, 0)
			v57:Play()
			v69 = RunService.RenderStepped:Connect(function() --[[ Line: 1080 ]]
				-- upvalues: v49 (ref), l_screenList_0 (ref)
				if v49 == false then
					v49 = true
					for _, v164 in pairs(l_screenList_0:GetChildren()) do
						v164.box.border.Visible = false
					end
					task.wait(0.5)
					for _, v166 in pairs(l_screenList_0:GetChildren()) do
						v166.box.border.Visible = true
					end
					task.wait(0.5)
					v49 = false
				end
			end)
			
			v76 = character.ChildAdded:Connect(function(v167)
				
				if v167.Name == "selectionError" then
					
					l_buttons_0.Visible = true
					
					l_binds_0.Visible = true
					
				end
				
			end)
			
			if not CollectionService:HasTag(character, "exe") then
				
				v64 = v61
				
			else
				
				v64 = v62
				
			end
			
			setSelectionCharacter("default", Enum.UserInputState.Begin)
			
			v73 = l_next_1.MouseButton1Click:Connect(function()
				
				setSelectionCharacter("next", Enum.UserInputState.Begin)
			end)
			
			-- [FIX PRIORITY] Alta prioridad para Next
			ContextActionService:BindActionAtPriority("next", setSelectionCharacter, false, 3000, Enum.KeyCode.D, Enum.KeyCode.ButtonR2, Enum.KeyCode.Right)
			
			v74 = l_previous_1.MouseButton1Click:Connect(function()
				
				setSelectionCharacter("previous", Enum.UserInputState.Begin)
			end)
			
			-- [FIX PRIORITY] Alta prioridad para Previous
			ContextActionService:BindActionAtPriority("previous", setSelectionCharacter, false, 3000, Enum.KeyCode.A, Enum.KeyCode.ButtonL2, Enum.KeyCode.Left)
			
			local v168 = v14.findCurrentMap()
			
			if #l_screenList_0:GetChildren() <= 2 then
				
				v14.requestEnviroment(v168, "soloSelection")
				
				v14.requestEnviroment(v168, "selection")
				
			else
				
				v14.requestEnviroment(v168, "selection")
				
			end
			
			local v169 = false
			
			local v170 = 1
			
			v77 = RunService.RenderStepped:Connect(function()
				if v169 == false then
					
					v169 = true
					
					if v170 + 1 <= #v66 then
						
						v170 = v170 + 1
						
					else
						
						v170 = 1
						
					end
					
					l_static_0.Image = "rbxassetid://" .. v66[v170]
					
					task.wait(0.05)
					
					v169 = false
					
				end
				
			end)
			
			for _, v172 in pairs(CollectionService:GetTagged("morphed")) do
				
				setSelectionDummy(v172)
				
			end
			
			v78 = CollectionService:GetInstanceAddedSignal("morphed"):Connect(function(v173)
				
				setSelectionDummy(v173)
				
				regularSoundEffects.select:Play()
				
			end)
			
			return
		else
			
			v27.props:ClearAllChildren()
			currentCamera.CameraType = Enum.CameraType.Custom
			
			ContextActionService:UnbindAction("next")
			
			ContextActionService:UnbindAction("previous")
			
			ContextActionService:UnbindAction("select")
			
			disconnectStuff({
				v73, 
				v74, 
				v75, 
				v76, 
				v77, 
				v78, 
				v69, 
				v68
			})
			
			l_binds_0.Visible = false
			
			v35:Stop()
			
			return
				
		end
		
	end
	
	local function setSelectionTransition()
		
		l_timer_0.Visible = false
		
		local v174 = v14.findCurrentMap()
		
		v14.requestEnviroment(v174, "mute")
		
		l_transition_0.BackgroundTransparency = 1
		
		v56 = TweenService:Create(l_transition_0, v52, {
			BackgroundTransparency = 0
		})
		
		v56:Play()
		
		if #CollectionService:GetTagged("sonicexe") > 0 then
			
			regularSoundEffects.laugh.SoundId = v65.sonicexe
			
		elseif #CollectionService:GetTagged("kolossos") > 0 then
			
			regularSoundEffects.laugh.SoundId = v65.kolossos
			
		elseif #CollectionService:GetTagged("tailsdoll") > 0 then
			
			regularSoundEffects.laugh.SoundId = v65.tailsdoll
			
		end
		
		regularSoundEffects.laugh:Play()
		
		task.delay(4, function()
			
			l_screen_0.Visible = false
			
			v56 = TweenService:Create(l_transition_0, v52, {
				BackgroundTransparency = 1
			})
			
			v56:Play()
			
			local v175 = v14.findCurrentMap()
			
			v14.requestEnviroment(v175, "regular")
			
			task.delay(3, function()
				
				v24.Visible = true
			end)
			
			v25.Visible = true
			
			v26.timer.Visible = true
			
			v26.message.Visible = false
			
			task.wait(2)
			
			l_timer_0.Visible = true
			
			selectionHud.Visible = false
			
		end)
		
	end
	
	setButtonFeedback(l_next_1)
	
	setButtonFeedback(l_previous_1)
	
	setButtonFeedback(l_select_1)
	
	makeSelectionTimerWork()
	
	local function enableSelectionScreen()
		
		selectionHud.Visible = true
		
		l_screen_0.Visible = true
		
		cameraLoop.setCameraLoop(currentCamera, humanoid, l_screen_0, v27, currentMap, RunService, TweenService, v13)
		
		if CollectionService:HasTag(character, "team1") or not CollectionService:HasTag(character, "team2") then
			
			local camerasList = {"camera1", "camera3"} 
			local randomCam = camerasList[math.random(1, #camerasList)]
			
			cameraLoop.setSelectionCamera(randomCam)
			
		else
			
			cameraLoop.setSelectionCamera("camera2")
			
		end
		
		if v23.Value ~= "" then
			
			l_gamemode_0.Text = v23.Value
			
			l_gamemode_0.shadow.Text = v23.Value
			
			l_gamemode_0.Visible = true
			
		else
			
			l_gamemode_0.Visible = false
			
		end
		
		local v178 = nil
		
		v178 = CollectionService:GetInstanceRemovedSignal("selecting"):Connect(function(v179)
			
			if v179 == character then
				
				v178:Disconnect()
				
				v178 = nil
				
				setSelectionTransition()
				
			end
			
		end)
		
	end
	
	v71 = CollectionService:GetInstanceAddedSignal("selecting"):Connect(function(v180)
		
		if v180 == character then
			
			enableSelectionScreen()
			
		end
		
	end)
	
	
	if CollectionService:HasTag(character, "selecting") then
		
		enableSelectionScreen()
		
	end
	
	v72 = l_screen_0:GetPropertyChangedSignal("Visible"):Connect(selection.setSelectionScreenState)
	
	selection.setSelectionScreenState()
	
	diedConnection = humanoid.Died:Connect(function()
		
		v35:Stop()
		
		ContextActionService:UnbindAction("next")
		
		ContextActionService:UnbindAction("previous")
		
		ContextActionService:UnbindAction("select")

        -- [FIX CRÍTICO] Desconectar eventos manuales que no limpia CAS
        disconnectStuff({
            v73, -- Clic en Next
            v74, -- Clic en Previous
            v75, -- Clic en Select
            v76, -- Evento Character Added
            v77, -- RenderStepped (Estática)
            v78, -- Morphed Added Signal
            v69, -- RenderStepped (Bordes)
            v68, -- Tween Completion
            characterAddedConn,   -- Limpieza de la nueva conexión
            characterRemovedConn  -- Limpieza de la nueva conexión
        })
		
		for _, v182 in pairs(v63) do
			
			v182:Destroy()
			
		end
		
		table.clear(v63)
		
	end)
	
end

return selection