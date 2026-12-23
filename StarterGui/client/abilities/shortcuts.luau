-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

--[[
    馃摉 DICCIONARIO MAESTRO: SHORTCUTS (UTILIDADES DE HABILIDADES)
    Este m贸dulo provee las funciones base que todas las habilidades usan (Hitboxes, Cooldowns, etc.)

    VARIABLES (Argumentos de setShortcuts pasados por el Nivel 2):
    v1  : Character (Model)
    v2  : LocalPlayer
    v3  : HumanoidRootPart
    v4  : Humanoid
    v5  : GUI/HUD
    _   : Torso (Omitido)
    v7  : MobileButtons (M贸dulo)
    v8  : TweenService
    v9  : ClientReplication (M贸dulo de Efectos)
    v10 : UserInputService
    v11 : RunService
    _   : CollectionService (Omitido/Enmascarado)
    v13 : Stats (PlayerGui.stats)
    v14 : DataStorage (M贸dulo de datos)
    v15 : AbilityRemote (FireServer)
    v16 : PlayerSounds (Remote/M贸dulo)
    v17 : Camera (Workspace.CurrentCamera)
]]

local v0 = {}
v0.setShortcuts = function(v1, v2, v3, v4, v5, _, v7, v8, v9, v10, v11, _, v13, v14, v15, v16, v17) --[[ Line: 3 ]] --[[ Name: setShortcuts ]]
	-- upvalues: v0 (copy)
	local v18 = {
		ready = Color3.fromRGB(255, 255, 255), 
		used = Color3.fromRGB(255, 0, 0), 
		charging = Color3.fromRGB(255, 255, 0), 
		active = Color3.fromRGB(0, 255, 0), 
		disabled = Color3.fromRGB(100, 100, 100)
	}
	local v19 = TweenInfo.new(0.08, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, true, 0)
	local v20 = TweenInfo.new(0.2, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, true, 0)
	v0.checkForCooldowns = function(v21, v22) --[[ Line: 25 ]] --[[ Name: checkForCooldowns ]]
		local v23 = false
		if v21:FindFirstChild(v22) then
			return true
		else
			if v21:FindFirstChild("local_" .. v22) then
				v23 = true
			end
			return v23
		end
	end

	v0.secureLocalCooldowns = function(v24, v25) --[[ Line: 46 ]] --[[ Name: secureLocalCooldowns ]]
		if v24:FindFirstChild(v25) == nil then
			local l_NumberValue_0 = Instance.new("NumberValue")
			local v27 = nil
			l_NumberValue_0.Name = "local_" .. v25
			l_NumberValue_0.Value = 0
			l_NumberValue_0.Parent = v24

			-- [FIX] Red de Seguridad: Autodestruir el cooldown local despu茅s de 3 segundos
			-- Esto evita que se congele en (0s) si el servidor rechaza la habilidad.
			task.delay(1, function()
				if l_NumberValue_0 and l_NumberValue_0.Parent then
					l_NumberValue_0:Destroy()
				end
			end)

			do
				local l_v27_0 = v27
				l_v27_0 = v24.ChildAdded:Connect(function(v29) --[[ Line: 63 ]]
					-- upvalues: v25 (copy), l_v27_0 (ref), l_NumberValue_0 (copy)
					if v29.Name == v25 then
						l_v27_0:Disconnect()
						l_v27_0 = nil
						l_NumberValue_0:Destroy()
					end
				end)
			end
		end
	end
	v0.verifyTap = function(v30, v31) --[[ Line: 81 ]] --[[ Name: verifyTap ]]
		-- upvalues: v1 (copy)
		if v31 then
			return
		else
			local v32 = v1:ViewportPointToRay(v30.X, v30.Y)
			local _ = Ray.new(v32.Origin, v32.Direction * 1000)
			return v32.Direction * 1000
		end
	end
	v0.setAbilityCooldowns = function(v34, v35, v36, v37, v38, v39) --[[ Line: 96 ]] --[[ Name: setAbilityCooldowns ]]
		-- upvalues: v8 (copy), v19 (copy), v18 (copy), v20 (copy), v0 (ref), v10 (copy), v3 (copy), v16 (copy), v2 (copy)
		for _, v41 in pairs(v36) do
			local v42 = v41[1]
			local l_icon_0 = v42.icon
			local _ = l_icon_0.ImageColor3
			local l_cooldown_0 = v42.cooldown
			local l_currentCooldown_0 = l_cooldown_0.currentCooldown
			local l_blood_0 = v42.blood
			local l_Name_0 = v42.Name
			local v49 = l_Name_0:sub(1, 1)
			local v50 = nil
			local v51 = false
			local v52 = nil
			local v53 = nil
			local v54 = v8:Create(l_icon_0, v19, {
				Size = UDim2.new(1, 0, 0.9, 0)
			})
			local v55 = v8:Create(l_icon_0, v19, {
				Position = UDim2.new(0, 0, 0.14, 0)
			})
			local v56 = nil
			local v57 = nil
			local v58 = nil
			local v59 = nil
			local v60 = nil
			local v61 = nil
			local v62 = nil
			local v63 = nil
			l_Name_0 = v49:upper() .. l_Name_0:sub(2, #l_Name_0)
			local function v65(v64) --[[ Line: 154 ]]
				-- upvalues: l_currentCooldown_0 (copy)
				if l_currentCooldown_0 ~= nil then
					-- [FIX DECIMALES] Redondeamos hacia arriba para mostrar entero (Ej: 18.7 -> 19)
					l_currentCooldown_0.Text = math.ceil(v64.Value)
				end
			end
			do
				local l_l_Name_0_0, l_v50_0, l_v51_0, l_v52_0, l_v53_0, l_v56_0, l_v57_0, l_v58_0, l_v59_0, l_v60_0, l_v61_0, l_v62_0, l_v63_0, l_v65_0 = l_Name_0, v50, v51, v52, v53, v56, v57, v58, v59, v60, v61, v62, v63, v65
				local function v80() --[[ Line: 165 ]]
					-- upvalues: v39 (copy), v38 (copy), v42 (copy), l_l_Name_0_0 (ref)
					if v39 == nil then
						if v38:FindFirstChild(v42.Name) and v42:GetAttribute('active') then
							require(v38[v42.Name])["cancel" .. l_l_Name_0_0]()
							return
						else
							return
						end
					else
						v39()
						return
					end
				end
				local function v82(v81) --[[ Line: 187 ]]
					-- upvalues: l_v52_0 (ref), l_v53_0 (ref), v8 (ref), l_icon_0 (copy), v18 (ref), l_cooldown_0 (copy), l_v65_0 (ref)
					l_v52_0 = TweenInfo.new(v81.Value, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
					l_v53_0 = v8:Create(l_icon_0, l_v52_0, {
						ImageColor3 = v18.ready
					})
					if not l_cooldown_0.Visible then
						l_cooldown_0.Visible = true
						l_v65_0(v81)
					end
					l_icon_0.ImageColor3 = v18.used
					l_v53_0:Play()
				end
				local function v92(v83) --[[ Line: 212 ]]
					-- upvalues: v42 (copy), l_blood_0 (copy), l_v51_0 (ref), v8 (ref), l_currentCooldown_0 (copy), v20 (ref), l_v65_0 (ref), l_cooldown_0 (copy), v54 (copy), v55 (copy), v0 (ref), l_v53_0 (ref), l_icon_0 (copy), v18 (ref), v82 (ref)
					if v42.Parent ~= nil then
						l_blood_0.ImageColor3 = Color3.fromRGB(255, 0, 0)
						l_v51_0 = true
						local l_Value_0 = v83.Value
						local v85 = v8:Create(l_currentCooldown_0, v20, {
							TextColor3 = Color3.fromRGB(0, 255, 0)
						})
						local v86 = nil
						local v87 = nil
						do
							local l_l_Value_0_0, l_v85_0, l_v86_0, l_v87_0 = l_Value_0, v85, v86, v87
							l_v86_0 = v83:GetPropertyChangedSignal("Value"):Connect(function() --[[ Line: 235 ]]
								-- upvalues: l_v65_0 (ref), v83 (copy), l_l_Value_0_0 (ref), l_v85_0 (ref)
								if l_v65_0 ~= nil then
									l_v65_0(v83)
								end
								if l_l_Value_0_0 - v83.Value >= 3 then
									l_v85_0:Play()
								end
								l_l_Value_0_0 = v83.Value
							end)
							l_v87_0 = v83.Destroying:Connect(function() --[[ Line: 254 ]]
								-- upvalues: l_cooldown_0 (ref), v54 (ref), v55 (ref), l_blood_0 (ref), l_v51_0 (ref), l_v85_0 (ref), l_l_Value_0_0 (ref), l_currentCooldown_0 (ref), v0 (ref), l_v87_0 (ref), l_v86_0 (ref), l_v53_0 (ref), v42 (ref), l_icon_0 (ref), v18 (ref)
								l_cooldown_0.Visible = false
								v54:Play()
								v55:Play()
								l_blood_0.ImageColor3 = Color3.fromRGB(0, 0, 0)
								l_v51_0 = false
								l_v85_0:Cancel()
								l_v85_0 = nil
								l_l_Value_0_0 = nil
								l_currentCooldown_0.TextColor3 = Color3.fromRGB(255, 255, 255)
								v0.disconnectStuff({
									l_v87_0, 
									l_v86_0
								})
								if l_v53_0 ~= nil then
									l_v53_0:Cancel()
								end
								if v42:GetAttribute("enabled") == true then
									if v42:GetAttribute("active") == false then
										l_icon_0.ImageColor3 = v18.ready
										return
									end
								else
									l_icon_0.ImageColor3 = v18.disabled
									l_cooldown_0.Visible = false
								end
							end)
							if v42:GetAttribute("active") == false and v42:GetAttribute("enabled") == true then
								v82(v83)
							end
						end
					end
				end
				local function v96() --[[ Line: 316 ]]
					-- upvalues: v10 (ref), v3 (ref), v18 (ref), l_icon_0 (copy), l_l_Name_0_0 (ref), v16 (ref)
					if not v10:HasTag(v3, "exe") then
						for _, v94 in pairs(v18) do
							if l_icon_0.ImageColor3 == v94 then
								local _ = l_l_Name_0_0
								if l_icon_0.ImageColor3 == v18.used then
									v16:FireServer(l_icon_0.ImageColor3, l_l_Name_0_0)
								else
									v16:FireServer(l_icon_0.ImageColor3, l_l_Name_0_0)
								end
							end
						end
					end
				end
				for _, v98 in pairs(v37) do
					if v98[1] == v42.Name then
						l_v50_0 = v98[2]
					end
				end
				if v35:FindFirstChild(l_v50_0) then
					v92(v35[l_v50_0])
				end
				if v42:GetAttribute("enabled") == false then
					l_icon_0.ImageColor3 = v18.disabled
					l_cooldown_0.Visible = false
				end
				l_v56_0 = v35.ChildAdded:Connect(function(v99) --[[ Line: 370 ]]
					-- upvalues: l_v50_0 (ref), v92 (ref)
					if v99.Name == l_v50_0 then
						v92(v99)
					end
				end)
				l_v57_0 = v42:GetAttributeChangedSignal("enabled"):Connect(function() --[[ Line: 380 ]]
					-- upvalues: v42 (copy), l_v53_0 (ref), l_icon_0 (copy), v18 (ref), l_cooldown_0 (copy), v38 (copy), l_l_Name_0_0 (ref), l_v51_0 (ref), v35 (copy), l_v50_0 (ref), v82 (ref)
					--
					if v42:GetAttribute("enabled") == false then
						if l_v53_0 ~= nil then
							l_v53_0:Cancel()
						end
						l_icon_0.ImageColor3 = v18.disabled
						l_cooldown_0.Visible = false
						--
						require(v38[v42.Name])["cancel" .. l_l_Name_0_0]()
						return
					elseif l_v51_0 == false then
						l_icon_0.ImageColor3 = v18.ready
						return
					else
						if v42:GetAttribute("active") == false and v42:GetAttribute("enabled") == true then
							local v100 = v35:WaitForChild(l_v50_0)
							v82(v100)
						end
						return
					end
				end)
				l_v58_0 = v42:GetAttributeChangedSignal("active"):Connect(function() --[[ Line: 419 ]]
					-- upvalues: v42 (copy), l_v53_0 (ref), l_icon_0 (copy), v18 (ref), l_cooldown_0 (copy), l_v51_0 (ref), v35 (copy), l_v50_0 (ref), v82 (ref)
					if v42:GetAttribute("active") == true and v42:GetAttribute("enabled") == true then
						if l_v53_0 ~= nil then
							l_v53_0:Cancel()
						end
						l_icon_0.ImageColor3 = v18.active
						l_cooldown_0.Visible = false
						return
					elseif l_v51_0 == false then
						if v42:GetAttribute("enabled") == true then
							l_icon_0.ImageColor3 = v18.ready
							return
						else
							l_icon_0.ImageColor3 = v18.disabled
							l_cooldown_0.Visible = false
							return
						end
					else
						if v42:GetAttribute("active") == false and v42:GetAttribute("enabled") == true then
							local v101 = v35:WaitForChild(l_v50_0)
							v82(v101)
						end
						return
					end
				end)
				l_v59_0 = v42:GetAttributeChangedSignal("charging"):Connect(function() --[[ Line: 468 ]]
					-- upvalues: v42 (copy)
					if v42:GetAttribute("charging") == true then
						v42.charging.Visible = true
						return
					else
						v42.charging.Visible = false
						return
					end
				end)
				l_v60_0 = v2.AttributeChanged:Connect(function(v102) --[[ Line: 482 ]]
					-- upvalues: v2 (ref), v80 (ref)
					if (v102 == "isDowned" or v102 == "isDead" or v102 == "isStunned") and v2:GetAttribute(v102) == true then
						v80()
					end
				end)
				l_v61_0 = v34.ChildAdded:Connect(function(v103) --[[ Line: 497 ]]
					-- upvalues: v80 (ref)
					if v103.Name == "grabbed" or v103.Name == "escaped" then
						v80()
					end
				end)
				l_v62_0 = l_icon_0:GetPropertyChangedSignal("ImageColor3"):Connect(v96)
				l_v63_0 = v42.Destroying:Connect(function() --[[ Line: 510 ]]
					-- upvalues: l_v65_0 (ref), v80 (ref), v82 (ref), v92 (ref), v96 (ref), v0 (ref), l_v63_0 (ref), l_v56_0 (ref), l_v57_0 (ref), l_v58_0 (ref), l_v59_0 (ref), l_v60_0 (ref), l_v61_0 (ref), l_v62_0 (ref)
					l_v65_0 = nil
					v80 = nil
					v82 = nil
					v92 = nil
					v96 = nil
					v0.disconnectStuff({
						l_v63_0, 
						l_v56_0, 
						l_v57_0, 
						l_v58_0, 
						l_v59_0, 
						l_v60_0, 
						l_v61_0, 
						l_v62_0
					})
				end)
				v96()
			end
		end
	end
	v0.changeMobileButtonImage = function(v104, v105, v106) --[[ Line: 536 ]] --[[ Name: changeMobileButtonImage ]]
		v104.Image = v105.requestAsset("abilityIcons", v106)
		v104.HoverImage = v105.requestAsset("abilityIcons", v106)
		v104.PressedImage = v105.requestAsset("abilityIcons", v106)
	end
	v0.linkSwingToAnimation = function(v107, v108) --[[ Line: 547 ]] --[[ Name: linkSwingToAnimation ]]
		-- upvalues: v17 (copy)
		local v109 = nil
		v109 = v107:GetMarkerReachedSignal("swoosh"):Connect(function() --[[ Line: 553 ]]
			-- upvalues: v108 (copy), v17 (ref)
			v108:Play()
			v17:FireServer("playSwing")
		end)
	end
	v0.setAnimationBoost = function(v110) --[[ Line: 564 ]] --[[ Name: setAnimationBoost ]]
		-- upvalues: v4 (copy), v2 (copy), v5 (copy), v7 (copy)
		local v111 = nil
		v111 = v110:GetMarkerReachedSignal("boost"):Connect(function() --[[ Line: 570 ]]
			-- upvalues: v4 (ref), v2 (ref), v5 (ref), v7 (ref)
			if v4.FloorMaterial ~= Enum.Material.Air and v2:GetAttribute("isRunning") == false then
				local l_LinearVelocity_0 = Instance.new("LinearVelocity")
				l_LinearVelocity_0.Name = "attackBoost"
				l_LinearVelocity_0.Attachment0 = v5:FindFirstChildOfClass("Attachment")
				l_LinearVelocity_0.ForceLimitMode = Enum.ForceLimitMode.PerAxis
				l_LinearVelocity_0.MaxAxesForce = Vector3.new(20000, 0, 20000, 0)
				l_LinearVelocity_0.VectorVelocity = v5.CFrame.LookVector * 17
				l_LinearVelocity_0.Parent = v5
				v7:AddItem(l_LinearVelocity_0, 0.15)
			end
		end)
	end
	v0.showCancelAbilityText = function(v113, v114) --[[ Line: 598 ]] --[[ Name: showCancelAbilityText ]]
		-- upvalues: v13 (copy), v9 (copy), v14 (copy)
		if v13:FindFirstChild("cancelText") then
			local l_cancelText_0 = v13.cancelText
			local l_bind_0 = l_cancelText_0:WaitForChild("bind")
			l_cancelText_0.Visible = true
			if v9.GamepadEnabled then
				local l_v9_StringForKeyCode_0 = v9:GetStringForKeyCode(Enum.KeyCode[v114])
				l_bind_0.Image = v14.requestAsset("bindIcons", l_v9_StringForKeyCode_0)
				return
			else
				l_bind_0.Image = v14.requestAsset("bindIcons", v113)
			end
		end
	end
	v0.disconnectStuff = function(v118) --[[ Line: 628 ]] --[[ Name: disconnectStuff ]]
		for _, v120 in pairs(v118) do
			if v120 ~= nil then
				v120:Disconnect()
				v120 = nil
			end
		end
	end
	v0.hasTag = function(v121, v122) --[[ Line: 645 ]] --[[ Name: hasTag ]]
		-- upvalues: v10 (copy)
		local v123 = false
		if v10:HasTag(v121, v122) then
			v123 = true
		end
		return v123
	end
	v0.setHitbox = function(v124, v125, v126, v127, v128, v129)
		table.clear(v128)

		v124[v125] = v11.RenderStepped:Connect(function()
			if v2:GetAttribute("isDowned") == false and v2:GetAttribute("isDead") == false and v2:GetAttribute("isStunned") == false then
				local v130 = {}
				for _, v132 in pairs(v126) do
					local l_workspace_PartsInPart_0 = workspace:GetPartsInPart(v132)
					for _, v135 in pairs(l_workspace_PartsInPart_0) do
						local v136 = false
						for _, v138 in pairs(v130) do
							if v138 == v135 and v136 == false then
								v136 = true
							end
						end

						if v136 == false then
							table.insert(v130, v135)
						end
					end
				end

				for _, v140 in pairs(v130) do
					if v3:IsAncestorOf(v140) == false and (v140.Name == "collision" or v140.Name == "blockHitbox") and v140.Parent.Parent then
						local l_Parent_0 = v140.Parent.Parent
						local v142 = false
						if not v10:HasTag(v3, "invisible") and (not v10:HasTag(l_Parent_0, "iframes") and not v10:HasTag(l_Parent_0, "invincibility") or v10:HasTag(l_Parent_0, "blocking")) then
							if v0.hasTag(v3, "exe") == true and v0.hasTag(l_Parent_0, "alive") == true then
								if v140.Name == "blockHitbox" and v10:HasTag(l_Parent_0, "blocking") or v140.Name == "collision" then
									v142 = true
								end
							elseif v0.hasTag(v3, "exe") == true and v0.hasTag(l_Parent_0, "turret") == true then
								v142 = true
							elseif v0.hasTag(v3, "alive") == true and v0.hasTag(l_Parent_0, "exe") == true then
								if not v10:HasTag(l_Parent_0, "stunned") then
									v142 = true
								end
							elseif v0.hasTag(v3, "alive") == true and v0.hasTag(l_Parent_0, "decoy") == true then
								v142 = true
							end
						end

						if v142 == true then
							local v143 = table.find(v128, l_Parent_0)
							local v144 = 0
							for _, v146 in pairs(v128) do
								if not v10:HasTag(v146, "decoy") and not v10:HasTag(v146, "turret") then
									v144 = v144 + 1
								end
							end

							if v143 == nil and (v127 == false and v144 <= 0 or v127 == true) then
								if v10:HasTag(v3, "canHit") or v10:HasTag(v3, "canGrab") or v10:HasTag(v3, "spinning") or v10:HasTag(v3, "pushing") then
									table.insert(v128, l_Parent_0)

									--[SISTEMA HÍBRIDO - 100% ANTI CRASH]
									-- v5 ya es tu HumanoidRootPart. v140 es la parte exacta que tocaste.
									-- Calculamos la distancia matemáticamente perfecta sin buscar nada.
									local clientDistance = (v5.Position - v140.Position).Magnitude
									
									-- [NUEVO] Print de depuración de Cliente para ver la petición REAL
									print(string.format("⚔️ [REAL HITREG CLIENTE] Solicitud enviada a Server -> Objetivo: %s | Parte Tocada: %s | Distancia: %.2f", l_Parent_0.Name, v140.Name, clientDistance))

									if v129 ~= nil then
										v129[1]:FireServer(v129[2], clientDistance)
									else
										v15:FireServer(l_Parent_0, clientDistance)
									end
								end
							end
						end
					end
				end
			end
		end)
	end

	v0.syncHitboxes = function(v147, v148, v149, v150, v151, v152, v153) --[[ Line: 826 ]] --[[ Name: syncHitboxes ]]
		-- upvalues: v0 (ref)
		local v154 = nil
		local v155 = nil
		local v156 = nil
		v154 = v147:GetMarkerReachedSignal("boost"):Connect(function() --[[ Line: 836 ]]
			-- upvalues: v148 (copy), v154 (ref), v0 (ref), v150 (copy), v151 (copy), v149 (copy), v153 (copy)
			for _, v158 in pairs(v148) do
				v158.Color = Color3.fromRGB(0, 255, 0)
			end
			v154:Disconnect()
			v154 = nil
			v0.setHitbox(v150, "mainHitbox", v148, v151, v149, v153)
		end)
		v155 = v147:GetMarkerReachedSignal("end"):Connect(function() --[[ Line: 854 ]]
			-- upvalues: v148 (copy), v155 (ref), v0 (ref), v150 (copy)
			for _, v160 in pairs(v148) do
				v160.Color = Color3.fromRGB(255, 0, 0)
			end
			v155:Disconnect()
			v155 = nil
			v0.disconnectStuff({
				v150.mainHitbox
			})
		end)
		v156 = v147.Stopped:Connect(function() --[[ Line: 872 ]]
			-- upvalues: v0 (ref), v150 (copy), v148 (copy), v154 (ref), v155 (ref), v156 (ref)
			v0.disconnectStuff({
				v150.mainHitbox
			})
			for _, v162 in pairs(v148) do
				v162.Color = Color3.fromRGB(255, 0, 0)
			end
			v0.disconnectStuff({
				v154, 
				v155, 
				v156
			})
		end)
		if not v147.IsPlaying then
			v147:Play(0.1, nil, v152 or 1)
		end
	end
	v0.requestRaycastParams = function(v163) --[[ Line: 895 ]] --[[ Name: requestRaycastParams ]]
		-- upvalues: v10 (copy), v3 (copy)
		local v164 = v10:HasTag(v3, "team1") and "team1" or v10:HasTag(v3, "team2") and "team2" or nil
		local v165 = RaycastParams.new()
		local v166 = {}
		local v167 = {}
		local v168 = {}
		local v169 = {}
		local l_Folder_0 = v163:FindFirstChildOfClass("Folder")
		for _, v172 in pairs(v10:GetTagged("morphed")) do
			for _, v174 in pairs(v172:GetDescendants()) do
				if v174.ClassName == "Part" and v174.Parent == v172 then
					table.insert(v166, v174)
				elseif #string.split(v174.Name, "Hitbox") == 2 then
					table.insert(v166, v174)
				end
			end
		end
		for _, v176 in pairs(v10:GetTagged("morphed")) do
			if not v10:HasTag(v176, "exe") then
				table.insert(v167, v176)
			end
		end
		if l_Folder_0 ~= nil then
			local l_invisibleWalls_0 = l_Folder_0:FindFirstChild("invisibleWalls")
			if l_invisibleWalls_0 ~= nil then
				v168 = l_invisibleWalls_0:GetChildren()
			end
		end
		if v164 ~= nil then
			v169 = v10:GetTagged(v164)
		end
		v165.FilterType = Enum.RaycastFilterType.Exclude
		v165.FilterDescendantsInstances = {
			v3, 
			v168, 
			v166, 
			v167, 
			v10:GetTagged("decoy"), 
			v10:GetTagged("turret"), 
			v10:GetTagged("water"), 
			v169
		}
		return v165
	end
	v0.checkForTargetsInTheWay = function(v178) --[[ Line: 977 ]] --[[ Name: checkForTargetsInTheWay ]]
		-- upvalues: v10 (copy), v3 (copy), v5 (copy), v15 (copy)
		local v179 = nil
		local v180 = nil
		local v181 = nil
		for _, v183 in pairs(workspace:GetPartsInPart(v178)) do
			if v183.Name == "collision" and v183.Parent.Parent then
				local l_Parent_1 = v183.Parent.Parent
				local v185 = v10:HasTag(l_Parent_1, "team1") and "team1" or v10:HasTag(l_Parent_1, "team2") and "team2" or nil
				local v186 = v10:HasTag(v3, "team1") and "team1" or v10:HasTag(v3, "team2") and "team2" or nil
				if v10:HasTag(l_Parent_1, "exe") then
					if v185 ~= v186 or v186 == nil then
						v179 = l_Parent_1
						v180 = v183.Position
						v181 = (v180 - v5.Position).Magnitude
					end
				elseif v10:HasTag(l_Parent_1, "decoy") then
					v15:FireServer(l_Parent_1)
				end
			end
		end
		return {
			v179, 
			v180, 
			v181
		}
	end
end
return v0