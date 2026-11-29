local v0 = {}
local activeBoostGhosts = {}
local TweenServ = game:GetService("TweenService")
local DebrisServ = game:GetService("Debris")
local peelOutLoops = {}

v0.setShortcuts = function(
	v1, 
	v2, 
	v3, 
	v4,
	v5, 
	v6, 
	v7, 
	v8, 
	v9, 
	v10,
	v11, 
	v12, 
	v13, 
	v14, 
	v15, 
	v16, 
	v17, 
	v18, 
	v19, 
	v20,
	v21, 
	v22, 
	v23,
	v24, 
	v25, 
	v26, 
	v27, 
	v28, 
	v29, 
	v30,
	v31,
	v32
) --[[ Line: 3 ]] --[[ Name: setShortcuts ]]
	local bloodVisualCooldowns = {}
	
    local l_saved_0 = v29.saved
    local l_text_0 = l_saved_0.text
    local v35 = TweenInfo.new(0.05, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
    local v36 = TweenInfo.new(0.3, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
    local _ = TweenInfo.new(0.3, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
    local _ = TweenInfo.new(0.6, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
    local v39 = TweenInfo.new(3, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
    local v40 = TweenInfo.new(0.5, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
    local v41 = TweenInfo.new(3.5, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
    local v42 = TweenInfo.new(1, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
    local v43 = TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false)
    local v44 = TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false, 0)
    local v45 = TweenInfo.new(0.7, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false, 0)
    local _ = TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false, 0)
    local v47 = TweenInfo.new(0.2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false, 0)
    local v48 = TweenInfo.new(2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false, 0)
    local v49 = TweenInfo.new(0.5, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, math.huge, true, 0)
    local _ = TweenInfo.new(0.5, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, true, 0)
    local v51 = v21:Create(l_saved_0, v45, { TextTransparency = 1 })
    local v52 = v21:Create(l_saved_0.stroke, v45, { Transparency = 1 })
    local v53 = v21:Create(l_text_0, v45, { TextTransparency = 1 })
    local v54 = v21:Create(l_text_0.stroke, v45, { Transparency = 1 })
    local v55 = v21:Create(v31, v45, { TextTransparency = 1 })
    
    local v56 = nil
    local strokeChild = v31:FindFirstChild("stroke") or v31:FindFirstChildOfClass("UIStroke")
    if strokeChild then
        v56 = v21:Create(strokeChild, v45, { Transparency = 1 })
    end

	local staticDecals = {
		5232079380, 
		5232079610, 
		5232079894, 
		5232086852 
	}
    local staticImages = {
        { 236543215, 0 }, 
        { 236543215, 180 }, 
        { 236777652, 0 }, 
        { 236777652, 180 }
    }
	local chargeHitSounds = { 
		109094622253199,
		78329062337604, 
		108724965974499,
		97360955145998
	}
    v0.getRotationBetween = function(v60, v61) --[[ Line: 95 ]] --[[ Name: getRotationBetween ]]
        local _ = v60:Dot(v61)
        local v63 = v60:Cross(v61)
        return CFrame.Angles(v63.X, v63.Y, v63.Z)
    end
    v0.positionShake = function(v64) --[[ Line: 105 ]] --[[ Name: positionShake ]]
        -- upvalues: v4 (copy), v0 (ref)
        local l_Magnitude_0 = (v64 - v4.Position).Magnitude
        if l_Magnitude_0 <= 40 then
            v0.shakeScreen(8, 12, 22)
            return
        elseif l_Magnitude_0 <= 75 then
            v0.shakeScreen(8, 7, 12)
            return
        else
            if l_Magnitude_0 <= 120 then
                v0.shakeScreen(8, 5, 9)
            end
            return
        end
    end
    v0.moveObject = function(v66, v67) --[[ Line: 128 ]] --[[ Name: moveObject ]]
        -- upvalues: v21 (copy), v48 (copy)
        if v66 ~= nil and v66.PrimaryPart ~= nil then
            v21:Create(v66.PrimaryPart, v48, {
                CFrame = v67
            }):Play()
        end
    end
    v0.setExeListHands = function(v68) --[[ Line: 138 ]] --[[ Name: setExeListHands ]]
        -- upvalues: v20 (copy), v21 (copy)
        local l_gui_0 = v68:WaitForChild("gui")
        local l_hand1_0 = l_gui_0:WaitForChild("hand1")
        local l_hand2_0 = l_gui_0:WaitForChild("hand2")
        local l_Position_0 = l_hand1_0.Position
        local l_Position_1 = l_hand2_0.Position
        local v74 = TweenInfo.new(0.2, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
        local v75 = nil
        local v76 = nil
        local v77 = nil
        local v78 = false
        v77 = v20.RenderStepped:Connect(function() --[[ Line: 168 ]]
            -- upvalues: v78 (ref), l_Position_0 (copy), l_Position_1 (copy), v75 (ref), v21 (ref), l_hand1_0 (copy), v74 (copy), v76 (ref), l_hand2_0 (copy)
            if v78 == false then
                v78 = true
                local v79 = math.random(-10, 10) / 1000
                local v80 = math.random(-5, 5) / 1000
                local v81 = math.random(-10, 10) / 1000
                local v82 = math.random(-5, 5) / 1000
                local v83 = UDim2.new(l_Position_0.X.Scale + v79, 0, l_Position_0.Y.Scale + v80, 0)
                local v84 = UDim2.new(l_Position_1.X.Scale + v81, 0, l_Position_1.Y.Scale + v82, 0)
                v75 = v21:Create(l_hand1_0, v74, {
                    Rotation = math.random(-45, 45), 
                    Position = v83
                })
                v76 = v21:Create(l_hand2_0, v74, {
                    Rotation = math.random(-45, 45), 
                    Position = v84
                })
                v75:Play()
                v76:Play()
                task.wait(0.08)
                v78 = false
            end
        end)
    end
    v0.setPhysicalScreenStatic = function(v85) --[[ Line: 209 ]] --[[ Name: setPhysicalScreenStatic ]]
        -- upvalues: v20 (copy), staticDecals (copy), staticImages (copy)
        if not v85 then return end
        
        -- [FIX] Usar spawn para que si falta un borde en el mapa, no trabe el script principal
        task.spawn(function()
            local v86 = v85:FindFirstChild("gui") and v85.gui:FindFirstChild("static") or v85:WaitForChild("static", 5)
            local l_border_0 = v85:WaitForChild("border", 5)
            local _ = v85:WaitForChild("light", 5)
            
            if not l_border_0 or not v86 then return end

            local v89 = false
            local v90 = 1
            local v91 = nil
            v91 = v20.RenderStepped:Connect(function() --[[ Line: 229 ]]
                if v89 == false then
                    v89 = true
                    if v90 + 1 <= #staticDecals then
                        v90 = v90 + 1
                    else
                        v90 = 1
                        if l_border_0.Transparency == 1 then
                            l_border_0.Transparency = 0
                        else
                            l_border_0.Transparency = 1
                        end
                    end
                    if v86 then
                        local success1, _ = pcall(function() return v86.Texture end)
                        local success2, _ = pcall(function() return v86.Image end)
                        if success1 then
                            v86.Texture = "rbxassetid://" .. staticDecals[v90]
                        elseif success2 then
                            v86.Image = "rbxassetid://" .. staticImages[v90][1]
                            v86.Rotation = staticImages[v90][2]
                        end
                    end
                    task.wait(0.05)
                    v89 = false
                end
            end)
        end)
    end
    v0.setExeListHands(v7)
    v0.setPhysicalScreenStatic(v7)
    v0.setPhysicalScreenStatic(v8)
    v0.setPhysicalScreenStatic(v9)
    v0.setPhysicalScreenStatic(v10)
    v0.setPhysicalScreenStatic(v6)
    v0.setPhysicalScreenStatic(v11)
    v0.setBloodStains = function(v92) --[[ Line: 291 ]] --[[ Name: setBloodStains ]]
        -- upvalues: v13 (copy), v16 (copy), v0 (ref)
        if v13.goreAndBlood.Value == true then
            v16.setScreenBloodStain(v92)
            v16.shakeController()
            v0.shakeScreen(4, 2, 5)
        end
    end
    v0.startHemorrhage = function(v93) --[[ Line: 308 ]] --[[ Name: startHemorrhage ]]
        -- upvalues: v17 (copy), v24 (copy)
        if v17:HasTag(v93, "slashBleedout") then
            local l_main_0 = v93:WaitForChild("torso"):WaitForChild("main")
            local v95 = v24:WaitForChild("hemorrhage"):Clone()
            local v96 = nil
            v95.Parent = l_main_0
            for _, v98 in pairs(v95:GetChildren()) do
                if v98.ClassName == "ParticleEmitter" then
                    v98.Enabled = true
                end
            end
            do
                local l_v96_0 = v96
                l_v96_0 = v17:GetInstanceRemovedSignal("slashBleedout"):Connect(function(v100) --[[ Line: 338 ]]
                    -- upvalues: v93 (copy), l_v96_0 (ref), v95 (copy)
                    if v100 == v93 then
                        l_v96_0:Disconnect()
                        l_v96_0 = nil
                        for _, v102 in pairs(v95:GetChildren()) do
                            if v102.ClassName == "ParticleEmitter" then
                                v102.Enabled = false
                            end
                        end
                        task.delay(2, function() --[[ Line: 359 ]]
                            -- upvalues: v95 (ref)
                            v95:Destroy()
                        end)
                    end
                end)
            end
        end
    end
    v0.setGamemodeMessage = function(v103) --[[ Line: 370 ]] --[[ Name: setGamemodeMessage ]]
        -- upvalues: v31 (copy), v30 (copy), v55 (copy), v56 (copy)
        v31.TextTransparency = 0
        local strokeChild = v31:FindFirstChild("stroke") or v31:FindFirstChildOfClass("UIStroke")
        if strokeChild then
            strokeChild.Transparency = 0
        end
        v31.Text = v103
        v31.Visible = true
        v30.heartbeat:Play()
        task.delay(4, function() --[[ Line: 386 ]]
            -- upvalues: v55 (ref), v56 (ref), v31 (ref)
            v55:Play()
            if v56 then v56:Play() end
            task.delay(1, function() --[[ Line: 394 ]]
                -- upvalues: v31 (ref)
                v31.Visible = false
            end)
        end)
    end
	
    v0.setSaveNotification = function(v104, v105) --[[ Line: 403 ]] --[[ Name: setSaveNotification ]]
        -- upvalues: v2 (copy), v17 (copy), v1 (copy), l_saved_0 (copy), l_text_0 (copy), v30 (copy), v51 (copy), v53 (copy), v52 (copy), v54 (copy)
        local v106 = workspace:WaitForChild(v104.Name)
        local l_Name_0 = v104.Name
        local l_v2_FirstChild_0 = v2:FindFirstChild(v104.Name)
        if #v17:GetTagged("blackout") > 0 then
            local v109 = v1.requestAsset("characters", "survivors")
            for _, v111 in pairs(v109) do
                if v17:HasTag(v106, v111) then
                    l_Name_0 = v111
                end
            end
        end
        if l_v2_FirstChild_0 ~= nil then
            local l_adminSettings_0 = l_v2_FirstChild_0:FindFirstChild("adminSettings")
            if l_adminSettings_0 ~= nil then
                local l_fakeUsername_0 = l_adminSettings_0:WaitForChild("fakeUsername")
                if l_fakeUsername_0.Value ~= "" then
                    l_Name_0 = l_fakeUsername_0.Value
                end
            end
        end
        if v105 == "savedBy" then
            l_saved_0.Text = "SAVED BY "
            l_text_0.Text = l_Name_0
        elseif v105 == "savedSomeone" then
            l_saved_0.Text = "SAVED "
            l_text_0.Text = l_Name_0
        elseif v105 == "revivedBy" then
            l_saved_0.Text = "REVIVED BY "
            l_text_0.Text = l_Name_0
        end
        if v105 ~= "revivedBy" then
            task.delay(0.3, function() --[[ Line: 477 ]]
                -- upvalues: v30 (ref)
                v30.saved:Play()
            end)
        end
        l_saved_0.TextTransparency = 0
        l_saved_0.stroke.Transparency = 0
        l_text_0.TextTransparency = 0
        l_text_0.stroke.Transparency = 0
        l_saved_0.Visible = true
        task.delay(4, function() --[[ Line: 496 ]]
            -- upvalues: v51 (ref), v53 (ref), v52 (ref), v54 (ref), l_saved_0 (ref)
            v51:Play()
            v53:Play()
            v52:Play()
            v54:Play()
            task.delay(1, function() --[[ Line: 507 ]]
                -- upvalues: l_saved_0 (ref)
                l_saved_0.Visible = false
            end)
        end)
    end
    v0.setSpeedRadiusParticles = function(v114)
	if v17:HasTag(v114, "speedRadius") then
		local l_torso_0 = v114:FindFirstChild("torso")
		local l_arm1_0 = v114:FindFirstChild("arm1")
		local l_arm2_0 = v114:FindFirstChild("arm2")
		
		-- Acceso seguro a las partes de colisión y manos del personaje
		local l_collision_0 = l_torso_0 and l_torso_0:FindFirstChild("collision")
		local l_hand_0 = l_arm1_0 and l_arm1_0:FindFirstChild("hand")
		if l_hand_0 and l_hand_0:FindFirstChild("hand") then l_hand_0 = l_hand_0.hand end
		local l_hand_1 = l_arm2_0 and l_arm2_0:FindFirstChild("hand")
		if l_hand_1 and l_hand_1:FindFirstChild("hand2") then l_hand_1 = l_hand_1.hand2 end

		-- Tabla para guardar los efectos que clonaremos para el SpellThief
		local clonedEffects = {}
		
		-- Buscamos el dummy de Silver en ReplicatedStorage (accesible para clientes)
		local rsDummies = game:GetService("ReplicatedStorage"):FindFirstChild("dummies")
		local selectionDummies = rsDummies and rsDummies:FindFirstChild("selection")
		local silverDummy = selectionDummies and selectionDummies:FindFirstChild("silver dummy")

		-- 1. Efectos del Torso (Collision -> particles -> speedRadius)
		if l_collision_0 then
			local particlesAtt = l_collision_0:FindFirstChild("particles")
			local speedRadiusPE = particlesAtt and particlesAtt:FindFirstChild("speedRadius")
			
			if speedRadiusPE then
				-- Silver nativo
				speedRadiusPE.Enabled = true
			elseif silverDummy then
				-- SpellThief: Clonamos las partículas del aura verde
				local s_col = silverDummy:FindFirstChild("torso") and silverDummy.torso:FindFirstChild("collision")
				local s_part = s_col and s_col:FindFirstChild("particles")
				local s_sr = s_part and s_part:FindFirstChild("speedRadius")
				if s_sr then
					local myAtt = l_collision_0:FindFirstChild("Thief_SpeedRadiusAtt")
					if not myAtt then
						myAtt = Instance.new("Attachment")
						myAtt.Name = "Thief_SpeedRadiusAtt"
						myAtt.Parent = l_collision_0
						table.insert(clonedEffects, myAtt)
					end
					local clonePE = s_sr:Clone()
					clonePE.Enabled = true
					clonePE.Parent = myAtt
					table.insert(clonedEffects, clonePE)
				end
			end
		end
		
		-- 2. Efectos de las Manos (handNeon y hand2Neon)
		local function handleHandParticles(myHand, dummyArmName, neonName)
			if not myHand then return end
			local nativeNeon = myHand:FindFirstChild(neonName)
			if nativeNeon then
				-- Silver nativo
				if nativeNeon:FindFirstChild("sparks") then nativeNeon.sparks.Enabled = true end
				if nativeNeon:FindFirstChild("handSparks") then nativeNeon.handSparks:Emit(25) end
			elseif silverDummy then
				-- SpellThief: Buscamos en el dummy y clonamos directamente los emisores de partículas a las manos actuales
				local s_arm = silverDummy:FindFirstChild(dummyArmName)
				local s_neon = s_arm and s_arm:FindFirstChild(neonName, true)
				if s_neon then
					for _, p in ipairs(s_neon:GetChildren()) do
						if p:IsA("ParticleEmitter") then
							local pClone = p:Clone()
							if pClone.Name == "handSparks" then
								pClone:Emit(25)
								pClone.Enabled = false -- Solo es una explosión (emit) no continuo
							else
								pClone.Enabled = true
							end
							pClone.Parent = myHand
							table.insert(clonedEffects, pClone)
						end
					end
				end
			end
		end
		
		handleHandParticles(l_hand_0, "arm1", "handNeon")
		handleHandParticles(l_hand_1, "arm2", "hand2Neon")

		local v122 = nil
		local v123 = nil
		local v124 = nil
		
		-- Refrescar aliados que YA tienen el buff cuando se castea
		for _, v126 in pairs(v17:GetTagged("speedRadiusBoost")) do
			local l_HumanoidRootPart_0 = v126:FindFirstChild("HumanoidRootPart")
			if l_HumanoidRootPart_0 and not l_HumanoidRootPart_0:FindFirstChild("speedRadius") then
				local v128 = v24.speedRadius:Clone()
				v128.speedRadius.Enabled = true
				v128.Parent = l_HumanoidRootPart_0
			end
		end
		
		-- Añadir el círculo a quienes se acerquen
		v122 = v17:GetInstanceAddedSignal("speedRadiusBoost"):Connect(function(v129)
			local l_HumanoidRootPart_1 = v129:FindFirstChild("HumanoidRootPart")
			if l_HumanoidRootPart_1 and not l_HumanoidRootPart_1:FindFirstChild("speedRadius") then
				local v131 = v24.speedRadius:Clone()
				v131.speedRadius.Enabled = true
				v131.Parent = l_HumanoidRootPart_1
			end
		end)
		
		-- Quitar el círculo a quienes se alejen
		v123 = v17:GetInstanceRemovedSignal("speedRadiusBoost"):Connect(function(v132)
			local l_HumanoidRootPart_2 = v132:FindFirstChild("HumanoidRootPart")
			if l_HumanoidRootPart_2 and l_HumanoidRootPart_2:FindFirstChild("speedRadius") then
				l_HumanoidRootPart_2.speedRadius.speedRadius.Enabled = false
				task.delay(1, function()
					if l_HumanoidRootPart_2:FindFirstChild("speedRadius") then
						l_HumanoidRootPart_2.speedRadius:Destroy()
					end
				end)
			end
		end)

		-- Desactivación (Fin de la habilidad)
		do
			local l_v122_0, l_v123_0, l_v124_0 = v122, v123, v124
			l_v124_0 = v17:GetInstanceRemovedSignal("speedRadius"):Connect(function(v137)
				if v137 == v114 then
					l_v124_0:Disconnect()
					l_v124_0 = nil
					l_v122_0:Disconnect()
					l_v122_0 = nil
					l_v123_0:Disconnect()
					l_v123_0 = nil
					
					-- 1. Limpieza de aliados
					for _, v139 in pairs(v17:GetTagged("morphed")) do
						local l_HumanoidRootPart_3 = v139:FindFirstChild("HumanoidRootPart")
						if l_HumanoidRootPart_3 and l_HumanoidRootPart_3:FindFirstChild("speedRadius") then
							local l_speedRadius_0 = l_HumanoidRootPart_3.speedRadius
							l_speedRadius_0.speedRadius.Enabled = false
							task.delay(1, function()
								if l_speedRadius_0 ~= nil then
									l_speedRadius_0:Destroy()
								end
							end)
						end
					end
					
					-- 2. Limpieza del SpellThief (Efectos Clonados)
					for _, effect in ipairs(clonedEffects) do
						if effect and effect.Parent then
							if effect:IsA("ParticleEmitter") then
								effect.Enabled = false
							end
							task.delay(1, function()
								if effect and effect.Parent then effect:Destroy() end
							end)
						end
					end
					
					-- 3. Limpieza de Silver nativo
					if l_collision_0 and l_collision_0:FindFirstChild("particles") and l_collision_0.particles:FindFirstChild("speedRadius") then
						l_collision_0.particles.speedRadius.Enabled = false
					end
					if l_hand_0 and l_hand_0:FindFirstChild("handNeon") then
						l_hand_0.handNeon.sparks.Enabled = false
					end
					if l_hand_1 and l_hand_1:FindFirstChild("hand2Neon") then
						l_hand_1.hand2Neon.sparks.Enabled = false
					end
				end
			end)
		end
	end
end
    v0.setBarrier = function(v142) --[[ Line: 662 ]] --[[ Name: setBarrier ]]
		-- upvalues: v17 (copy), v21 (copy), v47 (copy)
		if v17:HasTag(v142, 'Blehhh') then
			return
		end
		--
		if v17:HasTag(v142, "barrier") then
			v142:AddTag('Blehhh');
			--
			local l_Size_0 = v142.Size
			warn(l_Size_0)
            local v144 = nil
            local v145 = nil
            local v146 = nil
            v142.Transparency = 0
            v142.particles.sparks:Emit(30)
            v142.Size = Vector3.new(0, 0, 0, 0)
            v21:Create(v142, v47, {
                Size = l_Size_0
            }):Play()
            v144 = v17:GetInstanceAddedSignal("destroyedBarrier"):Connect(function(v147) --[[ Line: 687 ]]
                -- upvalues: v142 (copy)
                if v147 == v142 then
                    v142.particles.sparks:Emit(30)
                    v142.Transparency = 1
                    v142.CanCollide = false
                end
            end)
            v145 = v17:GetInstanceRemovedSignal("barrier"):Connect(function(v148) --[[ Line: 702 ]]
                -- upvalues: v142 (copy), v21 (ref), v47 (ref)
                if v148 == v142 then
                    v142.particles.removed:Emit(15)
                    v21:Create(v142, v47, {
                        Size = Vector3.new(0, 0, 0, 0)
                    }):Play()
                end
            end)
            do
                local l_v144_0, l_v145_0, l_v146_0 = v144, v145, v146
                l_v146_0 = v142.Destroying:Connect(function() --[[ Line: 715 ]]
                    -- upvalues: l_v146_0 (ref), l_v144_0 (ref), l_v145_0 (ref)
                    l_v146_0:Disconnect()
                    l_v146_0 = nil
                    l_v144_0:Disconnect()
                    l_v144_0 = nil
                    l_v145_0:Disconnect()
                    l_v145_0 = nil
                end)
            end
        end
    end
    v0.setHomingAttack = function(v152) --[[ Line: 736 ]] --[[ Name: setHomingAttack ]]
        local l_leg1_0 = v152:WaitForChild("leg1")
        local l_leg2_0 = v152:WaitForChild("leg2")
        l_leg1_0.shoe.effect1.sparks:Emit(30)
        l_leg1_0.shoe.effect1.fire.Enabled = true
        l_leg2_0.shoe.effect2.sparks:Emit(30)
        l_leg2_0.shoe.effect2.fire.Enabled = true
    end
    v0.stopHomingAttack = function(v155) --[[ Line: 754 ]] --[[ Name: stopHomingAttack ]]
        local l_leg1_1 = v155:WaitForChild("leg1")
        local l_leg2_1 = v155:WaitForChild("leg2")
        l_leg1_1.shoe.effect1.fire.Enabled = false
        l_leg2_1.shoe.effect2.fire.Enabled = false
    end
    v0.setMetalSonicFireState = function(v158, v159) --[[ Line: 768 ]] --[[ Name: setMetalSonicFireState ]]
        local l_particles_0 = v158:WaitForChild("torso"):WaitForChild("back"):WaitForChild("particles")
        if v159 == true then
            l_particles_0.sparks:Emit(25)
            l_particles_0.fire.LockedToPart = true
            l_particles_0.fire_B.LockedToPart = true
            l_particles_0.light.Enabled = true
        else
            l_particles_0.fire.LockedToPart = false
            l_particles_0.fire_B.LockedToPart = false
            l_particles_0.light.Enabled = false
        end
        l_particles_0.fire.Enabled = v159
        l_particles_0.fire_B.Enabled = v159
    end
    v0.setChargeEffect = function(v161, v162) --[[ Line: 804 ]] --[[ Name: setChargeEffect ]]
        -- upvalues: v24 (copy), v18 (copy), v3 (copy), v4 (copy), v0 (ref), chargeHitSounds (copy)
        local v163 = v24.smoke_2:Clone()
        v163.Parent = v162[2]
        v163.WorldPosition = v162[1]
        v163.smoke:Emit(20)
        local v164 = v24.hit:Clone()
        v164.Parent = v162[2]
        v164.WorldPosition = v162[1]
        v164.strikes:Emit(50)
        v18:AddItem(v163, 2)
        v18:AddItem(v164, 2)
        if v161 ~= v3 and v4:FindFirstChild("chargedBoost") == nil then
            local l_Magnitude_1 = (v4.Position - v162[1]).Magnitude
            if l_Magnitude_1 <= 25 then
                v0.shakeScreen(6, 10, 20)
            elseif l_Magnitude_1 <= 50 then
                v0.shakeScreen(6, 5, 10)
            elseif l_Magnitude_1 <= 75 then
                v0.shakeScreen(6, 3, 7)
            end
        end
        task.delay(2, function() --[[ Line: 853 ]]
            -- upvalues: v161 (copy), chargeHitSounds (ref)
            local l_torso_2 = v161:WaitForChild("torso"):WaitForChild("torso")
            local v167 = math.random(1, #chargeHitSounds)
            l_torso_2.chargeHit.SoundId = "rbxassetid://" .. chargeHitSounds[v167]
        end)
    end
    v0.setSmokeCharge = function(v168) --[[ Line: 868 ]] --[[ Name: setSmokeCharge ]]
        -- upvalues: v24 (copy), v18 (copy)
        local l_HumanoidRootPart_4 = v168:WaitForChild("HumanoidRootPart")
        local v170 = v24.smoke_2:Clone()
        v170.Parent = l_HumanoidRootPart_4
        v170.WorldPosition = l_HumanoidRootPart_4.Position - Vector3.new(0, 5, 0, 0)
        v170.smoke.Enabled = true
        task.delay(1, function() --[[ Line: 883 ]]
            -- upvalues: v170 (copy)
            v170.smoke.Enabled = false
        end)
        v18:AddItem(v170, 1.5)
    end
        v0.exitRingEffect = function(v171) --[[ Name: exitRingEffect ]]
        if not v171 then return end
        
        -- [FIX] Usamos WaitForChild con timeout de 3 segundos para evitar bloqueos infinitos
        local ring = v171:WaitForChild("ring", 3)
        if not ring then return end
        
        local attachment = ring:WaitForChild("attachment", 3)
        if not attachment then return end
        
        local sparkles = attachment:FindFirstChild("sparkles") -- FindFirstChild es mejor aquí
        if sparkles then
            sparkles:Emit(50)
        end
    end

    v0.flickRing = function(v172) --[[ Line: 907 ]] --[[ Name: flickRing ]]
        -- upvalues: v21 (copy), v49 (copy)
        local l_ring_0 = v172:WaitForChild("ring")
        local l_Highlight_0 = v172:FindFirstChildOfClass("Highlight")
        local v175 = v21:Create(l_ring_0, v49, {
            Transparency = 0.9
        })
        local v176 = nil
        local v177 = nil
        v175:Play()
        v176 = l_ring_0:GetPropertyChangedSignal("Transparency"):Connect(function() --[[ Line: 925 ]]
            -- upvalues: l_Highlight_0 (copy), l_ring_0 (copy), v176 (ref), v175 (copy)
            l_Highlight_0.OutlineTransparency = l_ring_0.Transparency
			l_Highlight_0.FillTransparency = l_ring_0.Transparency
            if l_ring_0.Transparency == 1 then
                v176:Disconnect()
                v176 = nil
                v175:Cancel()
            end
        end)
        v177 = v172.Destroying:Connect(function() --[[ Line: 949 ]]
            -- upvalues: v177 (ref), v176 (ref)
            v177:Disconnect()
            v177 = nil
            if v176 ~= nil then
                v176:Disconnect()
                v176 = nil
            end
        end)
    end
    v0.setShoeEffectsState = function(v178, v179) --[[ Line: 970 ]] --[[ Name: setShoeEffectsState ]]
        local l_leg1_2 = v178:WaitForChild("leg1")
        local l_leg2_2 = v178:WaitForChild("leg2")
        local l_shoe_0 = l_leg1_2:WaitForChild("shoe")
        local l_shoe_1 = l_leg2_2:WaitForChild("shoe")
        local l_effect1_0 = l_shoe_0:WaitForChild("effect1")
        local l_effect2_0 = l_shoe_1:WaitForChild("effect2")
        l_effect1_0.fire.Enabled = v179
        l_effect1_0.sparks.Enabled = v179
        l_effect2_0.fire.Enabled = v179
        l_effect2_0.sparks.Enabled = v179
    end
    v0.setForcedLandingParticles = function(v186) --[[ Line: 996 ]] --[[ Name: setForcedLandingParticles ]]
        -- upvalues: v17 (copy), v3 (copy), v0 (ref), v4 (copy), v23 (copy), v18 (copy)
        local v187 = RaycastParams.new()
        v187.FilterType = Enum.RaycastFilterType.Exclude
        v187.FilterDescendantsInstances = {
            v17:GetTagged("morphed")
        }
        local l_HumanoidRootPart_5 = v186:WaitForChild("HumanoidRootPart")
        local v189 = workspace:Raycast(l_HumanoidRootPart_5.Position, Vector3.new(0, -20, 0, 0), v187)
        if v3 == v186 then
            v0.shakeScreen(4, 10, 20)
        else
            local l_Magnitude_2 = (v4.Position - l_HumanoidRootPart_5.Position).Magnitude
            if l_Magnitude_2 <= 20 then
                v0.shakeScreen(6, 10, 20)
            elseif l_Magnitude_2 <= 40 then
                v0.shakeScreen(6, 5, 10)
            elseif l_Magnitude_2 <= 60 then
                v0.shakeScreen(6, 3, 7)
            end
        end
        if v189 ~= nil then
            local v191 = v23:WaitForChild("boostEffect"):Clone()
            v191.Parent = workspace
            v191.Position = v189.Position
            v191.glow.Enabled = true
            v191.specks:Emit(30)
            v191.effect:Emit(20)
            v191.attachment.shockwave:Emit(2)
            task.delay(1, function() --[[ Line: 1059 ]]
                -- upvalues: v191 (copy)
                v191.glow.Enabled = false
            end)
            v18:AddItem(v191, 2)
        end
    end
    v0.chargedPlayer = function() --[[ Line: 1070 ]] --[[ Name: chargedPlayer ]]
        -- upvalues: v4 (copy), v0 (ref), v18 (copy)
        local l_LinearVelocity_0 = Instance.new("LinearVelocity")
        l_LinearVelocity_0.Name = "chargedBoost"
        l_LinearVelocity_0.VectorVelocity = Vector3.new(0, 50, 0, 0)
        l_LinearVelocity_0.Attachment0 = v4:FindFirstChildOfClass("Attachment")
        l_LinearVelocity_0.ForceLimitMode = Enum.ForceLimitMode.PerAxis
        l_LinearVelocity_0.MaxAxesForce = Vector3.new(0, 20000, 0, 0)
        l_LinearVelocity_0.Parent = v4
        v0.shakeScreen(4, 10, 20)
        v18:AddItem(l_LinearVelocity_0, 0.1)
    end
    v0.setSoundState = function(v193, v194, v195) --[[ Line: 1095 ]] --[[ Name: setSoundState ]]
        -- upvalues: v19 (copy)
        if v194:IsAncestorOf(v195) == true then
            v195.SoundGroup = v19.soundEffects
            if v193 == "play" then
                v195:Play()
                return
            elseif v193 == "stop" then
                v195:Stop()
            end
        end
    end
    v0.setEscapedTransition = function() --[[ Line: 1117 ]] --[[ Name: setEscapedTransition ]]
        -- upvalues: v16 (copy), v28 (copy), v22 (copy)
        v16.setTransition(1, Color3.fromRGB(255, 255, 255))
        if v28.Value == false then
            v22.Visible = true
        end
    end
    v0.setHurtFrame = function() --[[ Line: 1130 ]] --[[ Name: setHurtFrame ]]
        -- upvalues: v16 (copy), v0 (ref)
        v16.createHurtEffect(Color3.fromRGB(255, 255, 255), 0.5)
        v0.shakeScreen(4, 1, 3)
        v16.shakeController()
    end
    v0.shakeScreen = function(v196, v197, v198) --[[ Line: 1140 ]] --[[ Name: shakeScreen ]]
        -- upvalues: v16 (copy)
        v16.shakeScreen(v196, v197, v198)
        v16.shakeController()
    end
    v0.setJetpackParticles = function(v199) --[[ Line: 1148 ]] --[[ Name: setJetpackParticles ]]
        local l_middle_0 = v199:WaitForChild("middle")
        local l_hole_0 = v199["1"]:WaitForChild("hole")
        local l_hole2_0 = v199["2"]:WaitForChild("hole")
        local l_holeAttachment_0 = l_hole_0:WaitForChild("holeAttachment")
        local l_holeAttachment_1 = l_hole2_0:WaitForChild("holeAttachment")
        l_middle_0.light.Enabled = true
        l_holeAttachment_0.fire.Enabled = true
        l_holeAttachment_1.fire.Enabled = true
        l_holeAttachment_0.specks:Emit(30)
        l_holeAttachment_1.specks:Emit(30)
        l_holeAttachment_0.smoke:Emit(15)
        l_holeAttachment_1.smoke:Emit(15)
        task.delay(0.5, function() --[[ Line: 1179 ]]
            -- upvalues: l_middle_0 (copy), l_holeAttachment_0 (copy), l_holeAttachment_1 (copy)
            l_middle_0.light.Enabled = false
            l_holeAttachment_0.fire.Enabled = false
            l_holeAttachment_1.fire.Enabled = false
        end)
    end
    v0.chargeJetpackParticles = function(v205) --[[ Line: 1190 ]] --[[ Name: chargeJetpackParticles ]]
        local l_hole_1 = v205["1"]:WaitForChild("hole")
        local l_hole2_1 = v205["2"]:WaitForChild("hole")
        local l_holeAttachment_2 = l_hole_1:WaitForChild("holeAttachment")
        local l_holeAttachment_3 = l_hole2_1:WaitForChild("holeAttachment")
        l_holeAttachment_2.smoke:Emit(2)
        l_holeAttachment_3.smoke:Emit(2)
        l_holeAttachment_2.specks.Enabled = true
        l_holeAttachment_3.specks.Enabled = true
    end
    v0.stopJetpackParticles = function(v210) --[[ Line: 1212 ]] --[[ Name: stopJetpackParticles ]]
        local l_hole_2 = v210["1"]:WaitForChild("hole")
        local l_hole2_2 = v210["2"]:WaitForChild("hole")
        local l_holeAttachment_4 = l_hole_2:WaitForChild("holeAttachment")
        local l_holeAttachment_5 = l_hole2_2:WaitForChild("holeAttachment")
        l_holeAttachment_4.fire.Enabled = false
        l_holeAttachment_5.fire.Enabled = false
        l_holeAttachment_4.specks.Enabled = false
        l_holeAttachment_5.specks.Enabled = false
    end
    v0.tweenProjectilePosition = function(v215, v216, v217, v218, v219) --[[ Line: 1234 ]] --[[ Name: tweenProjectilePosition ]]
        -- upvalues: v21 (copy), v35 (copy)
        if v215 ~= nil then
            local v220 = v219 or CFrame.new(v216)
            if v217 ~= nil and v219 == nil then
                v220 = CFrame.new(v216, v217)
            end
            if v218 == nil then
                v21:Create(v215, v35, {
                    CFrame = v220
                }):Play()
                return
            else
                local v221 = TweenInfo.new(v218, Enum.EasingStyle.Bounce, Enum.EasingDirection.Out, 0, false, 0)
                if v215.Name == "heatWave" then
                    v221 = TweenInfo.new(v218, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
                end
                v21:Create(v215, v221, {
                    CFrame = v220
                }):Play()
            end
        end
    end
    v0.setHammerProjectileImpact = function(v222) --[[ Line: 1271 ]] --[[ Name: setHammerProjectileImpact ]]
        -- upvalues: v24 (copy), v18 (copy)
        local l_Sound_0 = Instance.new("Sound")
        local v224 = v24.hit:Clone()
        l_Sound_0.Name = "impact"
        l_Sound_0.SoundId = "rbxassetid://9113225979"
        l_Sound_0.Volume = 1
        l_Sound_0.Parent = v222
        l_Sound_0:Play()
        v224.Parent = v222
        v224.WorldPosition = v222.Position
        v224.strikes:Emit(15)
        v18:AddItem(l_Sound_0, 2)
        v18:AddItem(v224, 2)
    end
    v0.setOrbStartUpParticles = function(v225, v226) --[[ Line: 1303 ]] --[[ Name: setOrbStartUpParticles ]]
        -- upvalues: v17 (copy)
        if v17:HasTag(v225, "chargingOrb") or v226 == true then
            local l_middle_1 = v225:WaitForChild("arm2"):WaitForChild("hand"):WaitForChild("hand2"):WaitForChild("middle")
            l_middle_1.charge:Emit(10)
            l_middle_1.charge.Enabled = true
            l_middle_1.core.Enabled = true
            l_middle_1.charge.Transparency = NumberSequence.new(0, 0)
            l_middle_1.core.Transparency = NumberSequence.new(0, 0)
            local v228 = nil
            local v229 = nil
            do
                local l_v228_0, l_v229_0 = v228, v229
                l_v228_0 = l_middle_1.charge:GetPropertyChangedSignal("Enabled"):Connect(function() --[[ Line: 1334 ]]
                    -- upvalues: l_middle_1 (copy), l_v228_0 (ref), l_v229_0 (ref)
                    if l_middle_1.charge.Enabled == false then
                        l_v228_0:Disconnect()
                        l_v228_0 = nil
                        l_v229_0:Disconnect()
                        l_v229_0 = nil
                        l_middle_1.charge.Enabled = false
                        l_middle_1.core.Enabled = false
                        l_middle_1.charge.Transparency = NumberSequence.new(1, 1)
                        l_middle_1.core.Transparency = NumberSequence.new(1, 1)
                    end
                end)
                l_v229_0 = v17:GetInstanceRemovedSignal("chargingOrb"):Connect(function(v232) --[[ Line: 1361 ]]
                    -- upvalues: v225 (copy), l_middle_1 (copy)
                    if v232 == v225 then
                        l_middle_1.charge.Enabled = false
                    end
                end)
            end
        end
    end
    v0.setOrbProjectileEffects = function(_) --[[ Line: 1373 ]] --[[ Name: setOrbProjectileEffects ]]
        -- upvalues: v17 (copy), v24 (copy)
        for _, v235 in pairs(v17:GetTagged("orb")) do
            if v235:FindFirstChild("endAttachment") == nil then
                local v236 = v24:WaitForChild("orbProjectile"):Clone()
                local l_Attachment_0 = Instance.new("Attachment")
                l_Attachment_0.Name = "endAttachment"
                v236.Parent = v235
                l_Attachment_0.Parent = v235
                l_Attachment_0.Position = Vector3.new(0, 0, 12, 0)
                v236.beam.Attachment1 = l_Attachment_0
            end
        end
    end
    v0.setOrbProjectileImpact = function(v238) --[[ Line: 1401 ]] --[[ Name: setOrbProjectileImpact ]]
        -- upvalues: v17 (copy), v4 (copy), v24 (copy), v0 (ref)
        if v238 == nil then
            v238 = v17:GetTagged("orb")[1]
        end
        local l_orbProjectile_0 = v238 and v238:FindFirstChild("orbProjectile")
        local l_Magnitude_3 = (v4.Position - v238.Position).Magnitude
		v238.Transparency = 1
		if l_orbProjectile_0 then
			l_orbProjectile_0:Destroy()
		end
        local l_Sound_1 = Instance.new("Sound")
        l_Sound_1.Volume = 1
        l_Sound_1.SoundId = "rbxassetid://85711612191029"
        l_Sound_1.Parent = v238
        l_Sound_1:Play()
        local v243 = v24.orbImpact:Clone()
        v243.Parent = v238
        v243.WorldPosition = v238.Position
        v243.sparks:Emit(30)
        v243.wave:Emit(5)
        if l_Magnitude_3 <= 25 then
            v0.shakeScreen(5, 8, 16)
            return
        elseif l_Magnitude_3 <= 50 then
            v0.shakeScreen(5, 4, 8)
            return
        else
            if l_Magnitude_3 <= 75 then
                v0.shakeScreen(5, 2, 4)
            end
            return
        end
    end
    v0.bloodyHitParticles = function(v244) --[[ Line: 1465 ]] --[[ Name: bloodyHitParticles ]]
        -- upvalues: v13 (copy), v24 (copy), v17 (copy), v23 (copy), v25 (copy), v20 (copy), v3 (copy), v0 (ref), v21 (copy), v43 (copy), v18 (copy)
		
        if bloodVisualCooldowns[v244] and (tick() - bloodVisualCooldowns[v244] < 1.25) then
            return
        end
		
        bloodVisualCooldowns[v244] = tick()
		
        if v13.goreAndBlood.Value == true then
            local _ = v244:WaitForChild("HumanoidRootPart")
            local l_torso_3 = v244:WaitForChild("torso"):WaitForChild("torso")
            local v247 = v24:WaitForChild("blood"):Clone()
            local v248 = {}
            if v17:HasTag(v244, "metalsonic") then
                v247.blood.Color = ColorSequence.new(Color3.fromRGB(0, 0, 0), Color3.fromRGB(0, 0, 0))
                v247.blood_2.Color = ColorSequence.new(Color3.fromRGB(0, 0, 0), Color3.fromRGB(0, 0, 0))
            end
            local function v259() --[[ Line: 1493 ]]
                -- upvalues: v23 (ref), v244 (copy), v25 (ref), v248 (copy), v20 (ref), v3 (ref), v17 (ref), v0 (ref), v21 (ref), v43 (ref), v18 (ref)
                local v249 = v23.bloodPart:Clone()
                v249.Velocity = Vector3.new(math.random(-10, 10), 0, math.random(-10, 10))
                v249.CFrame = v244:GetPivot()
                v249.Parent = v25
                table.insert(v248, v249)
                local v250 = nil
                local v251 = false
                v250 = v20.RenderStepped:Connect(function() --[[ Line: 1514 ]]
                    -- upvalues: v251 (ref), v3 (ref), v244 (ref), v17 (ref), v248 (ref), v249 (copy), v23 (ref), v0 (ref), v21 (ref), v43 (ref), v25 (ref), v250 (ref)
                    if v251 == false then
                        v251 = true
						-- FIX START: Force gravity and strict raycast check
                        v249.Velocity = v249.Velocity - Vector3.new(0, 1.5, 0)
                        
                        local v252 = RaycastParams.new()
                        v252.FilterType = Enum.RaycastFilterType.Exclude
                        v252.FilterDescendantsInstances = {
                            v3, 
                            v244, 
                            v17:GetTagged("morphed"), 
                            v248
                        }
                        
                        -- Raycast downwards from the drop
local v253 = workspace:Raycast(v249.Position, Vector3.new(0, -4, 0), v252)

local isValidSurface = false
if v253 ~= nil then
    local hitPart = v253.Instance
    
    -- Solo permite que la sangre caiga si la parte está ANCLADA (Es parte del mapa)
    -- Y si es visible y sólida. Esto ignora jugadores, hitboxes móviles y accesorios.
    if hitPart.Anchored == true 
       and hitPart.CanCollide == true 
       and hitPart.Transparency < 1 
       and hitPart.Name ~= "HumanoidRootPart" then
        isValidSurface = true
    end
end

if isValidSurface then
                            local v254 = v23.blood:Clone()
                            local v255 = math.random(2, 5) / 10
                            local v256 = Vector3.new((v254.Size.X + math.random(0, 25) / 10) * v255, v254.Size.Y, (v254.Size.Z + math.random(0, 25) / 10) * v255)
                            local v257 = v0.getRotationBetween(v254.CFrame.UpVector, v253.Normal)
                            local v258 = v21:Create(v254, v43, {
                                Size = v256
                            })
                            if v17:HasTag(v244, "metalsonic") then
                                v254.Color = Color3.fromRGB(0, 0, 0)
                            end
                            v254.splat.PlaybackSpeed = math.random(80, 120) / 100
                            v254.splat:Play()
                            v254.bloodAttachment.blood:Emit(10)
                            v254.Size = Vector3.new(0, 0, 0, 0)
                            v254.Position = v253.Position
                            v254.CFrame = v254.CFrame * v257
                            v254.Parent = v25
                            v258:Play()
                            v250:Disconnect()
                            v250 = nil
                        end
						-- FIX END
                        task.wait(0.1)
                        v251 = false
                    end
                end)
                v18:AddItem(v249, 3)
            end
                v259()
            v259 = nil
            v247.Parent = l_torso_3
            v247.WorldCFrame = l_torso_3.CFrame
            v247.blood:Emit(12)
            v247.blood_2:Emit(100)
            v18:AddItem(v247, 3)
        end
    end
	v0.regularHitParticles = function(v261)
		if not v261 then return end

		-- Fallback maestro para soportar Decoys, Clones y Skins
		local torsoFolder = v261:FindFirstChild("torso")
		local l_torso_4 = (torsoFolder and torsoFolder:FindFirstChild("torso")) or v261:FindFirstChild("HumanoidRootPart")
		if not l_torso_4 then return end

		local hitAsset = v24:FindFirstChild("hit")
		if not hitAsset then return end

		local v263 = hitAsset:Clone()
		v263.Parent = l_torso_4
		v263.WorldCFrame = l_torso_4.CFrame

		if v263:FindFirstChild("strikes") then
			v263.strikes:Emit(10)
		end
		v18:AddItem(v263, 3)
	end
    v0.playHitAnimation = function() --[[ Line: 1642 ]] --[[ Name: playHitAnimation ]]
        -- upvalues: v15 (copy)
        v15.requestHitAnimation():Play(0.2)
    end
    v0.playHardBlockAnimation = function() --[[ Line: 1652 ]] --[[ Name: playHardBlockAnimation ]]
        local animatorModule = require(script.Parent.Parent.Parent:WaitForChild("animator"))
        if animatorModule and animatorModule.requestHardBlockAnimation then
            animatorModule.requestHardBlockAnimation():Play(0.2, nil, 0.8)
        end
    end
	
	 -- [NUEVO] LÓGICA DEL FANTASMA DE EVASIÓN CORREGIDA
    v0.playEvadeAnimation = function(targetCharacter)
        if not targetCharacter then return end
        
        -- 1. Capturar la pose EXACTA creando el clon en el mismo frame
        local ghostFolder = Instance.new("Folder")
        ghostFolder.Name = "EvadeGhost_" .. targetCharacter.Name
        ghostFolder.Parent = workspace.CurrentCamera
        
        for _, part in ipairs(targetCharacter:GetDescendants()) do
            if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" and part.Transparency < 1 then
                local wasArchivable = part.Archivable
                part.Archivable = true
                local clone = part:Clone()
                part.Archivable = wasArchivable
                
                if clone then
                    -- Limpiar scripts, físicas, partículas, dejando solo la malla visual
                    for _, child in ipairs(clone:GetChildren()) do
                        if not child:IsA("DataModelMesh") and not child:IsA("Decal") and not child:IsA("Texture") then
                            child:Destroy()
                        end
                    end
                    
                    clone.Anchored = true
                    clone.CanCollide = false
                    clone.CanTouch = false
                    clone.CanQuery = false
                    clone.Massless = true
                    clone.CFrame = part.CFrame
                    
                    -- Efecto de energía de evasión (Color Neon Celeste)
                    clone.Color = Color3.fromRGB(0, 150, 255)
                    clone.Material = Enum.Material.Neon
                    clone.Transparency = 0.3
                    
                    if clone:IsA("MeshPart") then
                        clone.TextureID = "" 
                    end
                    
                    clone.Parent = ghostFolder
                    
                    game:GetService("TweenService"):Create(clone, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Transparency = 1}):Play()
                    
                    local decal = clone:FindFirstChildOfClass("Decal")
                    if decal then
                        game:GetService("TweenService"):Create(decal, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Transparency = 1}):Play()
                    end
                end
            end
        end
        game:GetService("Debris"):AddItem(ghostFolder, 0.6)
        
        -- 2. Reproducir la animación SOLO si es nuestro personaje local (v3)
        if targetCharacter == v3 then
            local animatorModule = require(script.Parent.Parent.Parent:WaitForChild("animator"))
            if animatorModule and animatorModule.playEvadeAnimation then
                animatorModule.playEvadeAnimation()
            end
        end
    end
	
    v0.setFireTornadoParticles = function(v264) --[[ Line: 1662 ]] --[[ Name: setFireTornadoParticles ]]
        -- upvalues: v17 (copy)
        if v17:HasTag(v264, "spinning") or v17:HasTag(v264, "thiefSpinning") then -- [FIX ISOLATION]
            local l_torso_5 = v264:FindFirstChild("torso")
            local l_collision_1 = l_torso_5 and l_torso_5:FindFirstChild("collision")
            local hrp = v264:FindFirstChild("HumanoidRootPart")
            
            if l_collision_1 then
                -- Usamos WaitForChild seguro
                local specks = l_collision_1:WaitForChild("specks", 2)
                local fire = l_collision_1:WaitForChild("fire", 2)
                local spikes = l_collision_1:WaitForChild("spikes", 2)
                
                if specks and specks:IsA("ParticleEmitter") then specks:Emit(50) end
                if fire and fire:IsA("ParticleEmitter") then fire.Enabled = true end
                if spikes and spikes:IsA("ParticleEmitter") then spikes.Enabled = true end
            end
            
            -- [NUEVO VISUAL FIRME ANTI-TILT: FIRE TORNADO MESH]
            local visualMeshConn = nil
            local meshClone = nil
            
            if hrp and l_torso_5 and l_torso_5:FindFirstChild("torso") then
                local actualTorso = l_torso_5.torso
                local localStorage = game:GetService("ReplicatedStorage"):FindFirstChild("localStorage")
                local tornadoPrefab = localStorage and localStorage:FindFirstChild("fireTornado")
                
                if tornadoPrefab then
                    meshClone = tornadoPrefab:Clone()
                    meshClone.Name = "FirmFireTornadoVisual"
                    meshClone.Anchored = true -- Al aislar sus físicas evitamos peso fantasma
                    meshClone.CanCollide = false
                    meshClone.CanTouch = false
                    meshClone.CanQuery = false
                    meshClone.Massless = true
                    meshClone.Parent = hrp -- Conservamos la relación limpia 
                    
                    -- Render de cámara libre (Inclinación bloqueada, copia estricta del Yaw animado del Torso)
                    visualMeshConn = game:GetService("RunService").RenderStepped:Connect(function()
                        if not meshClone or not meshClone.Parent or not actualTorso or not hrp.Parent then
                            if visualMeshConn then visualMeshConn:Disconnect() end
                            return
                        end
                        
                        -- Cachar la orientación frontal pura (1, 0, 1 quita cualquier inclinación diagonal y caídas)
                        local flatLook = actualTorso.CFrame.LookVector * Vector3.new(1, 0, 1)
                        if flatLook.Magnitude > 0.001 then
                            flatLook = flatLook.Unit
                            meshClone.CFrame = CFrame.lookAt(hrp.Position, hrp.Position + flatLook)
                        else
                            -- Fallback natural
                            meshClone.CFrame = CFrame.new(hrp.Position)
                        end
                    end)
                end
            end
            
            local v268 = nil
            do
                local l_v268_0 = v268
                
                local function cleanupTornadoParticles(removedChar)
                    if removedChar == v264 then
                        if l_v268_0 then l_v268_0:Disconnect() l_v268_0 = nil end
                        
                        -- Detener Inyeccion Fix Visual!
                        if visualMeshConn then visualMeshConn:Disconnect() visualMeshConn = nil end
                        if meshClone then meshClone:Destroy() end
                        
                        if l_collision_1 then
                            local fire = l_collision_1:FindFirstChild("fire")
                            local spikes = l_collision_1:FindFirstChild("spikes")
                            if fire and fire:IsA("ParticleEmitter") then fire.Enabled = false end
                            if spikes and spikes:IsA("ParticleEmitter") then spikes.Enabled = false end
                        end
                    end
                end

                if v17:HasTag(v264, "spinning") then
                    l_v268_0 = v17:GetInstanceRemovedSignal("spinning"):Connect(cleanupTornadoParticles)
                else
                    l_v268_0 = v17:GetInstanceRemovedSignal("thiefSpinning"):Connect(cleanupTornadoParticles)
                end
            end
        end
    end
	
	
    v0.setHeatWaveParticles = function(v271) --[[ Line: 1708 ]] --[[ Name: setHeatWaveParticles ]]
        local l_arm1_1 = v271.arm1
        local l_arm2_1 = v271.arm2
        local l_hand_2 = l_arm1_1.hand.hand
        local l_hand2_1 = l_arm2_1.hand.hand2
        l_hand_2.specks:Emit(30)
        l_hand_2.fire.Enabled = true
        l_hand2_1.specks:Emit(30)
        l_hand2_1.fire.Enabled = true
        task.delay(1, function() --[[ Line: 1729 ]]
            -- upvalues: l_hand_2 (copy), l_hand2_1 (copy)
            l_hand_2.fire.Enabled = false
            l_hand2_1.fire.Enabled = false
        end)
    end
    v0.setHeatWavePunchParticles = function(v276) --[[ Line: 1739 ]] --[[ Name: setHeatWavePunchParticles ]]
        -- upvalues: v3 (copy), v17 (copy), v24 (copy), v23 (copy), v25 (copy), v18 (copy)
        local v277 = RaycastParams.new()
        v277.FilterType = Enum.RaycastFilterType.Exclude
        v277.FilterDescendantsInstances = {
            v3, 
            v17:GetTagged("morphed")
        }
        local l_arm1_2 = v276.arm1
        local l_arm2_2 = v276.arm2
        local l_hand_3 = l_arm1_2.hand.hand
        local l_hand2_2 = l_arm2_2.hand.hand2
        local v282 = workspace:Raycast(l_hand_3.Position + Vector3.new(0, 2, 0, 0), Vector3.new(0, -5, 0, 0), v277)
        local v283 = v24.smoke_2:Clone()
        if v282 ~= nil then
            local v284 = v23.impact:Clone()
            local l_Instance_0 = v282.Instance
            v284.Parent = v25
            v284:PivotTo(CFrame.new(v282.Position))
            v284.CFrame = v284.CFrame * CFrame.Angles(1.5707963267948966, 0, 0)
            v284.Position = v284.Position + Vector3.new(0, 0.5, 0, 0)
            v284.Material = v282.Material
            v284.Color = v282.Instance.Color
            v284.MaterialVariant = tostring(l_Instance_0.MaterialVariant)
            for _ = math.random(3, 5), 0, -1 do
                local v287 = v23.stuff:Clone()
                v287.Material = v282.Material
                v287.Color = v282.Instance.Color
                v287.MaterialVariant = tostring(l_Instance_0.MaterialVariant)
                v287.Parent = v25
                v287:PivotTo(CFrame.new(v284.Position))
                v287.Orientation = Vector3.new(math.random(-360, 360), math.random(-360, 360), math.random(-360, 360))
                v287.Velocity = Vector3.new(math.random(-20, 20), 50, math.random(-20, 20))
            end
        end
        l_hand_3.fire.Enabled = false
        l_hand2_2.fire.Enabled = false
        v283.Parent = l_hand_3
        v283.smoke:Emit(30)
        v18:AddItem(v283, 2)
    end
    v0.setHeatWaveTarget = function(v288, v289)
        local l_HumanoidRootPart_7 = v288:WaitForChild("HumanoidRootPart")
        local l_LinearVelocity_1 = Instance.new("LinearVelocity")
        local v292 = v24.heatWave:Clone()
        local v293 = v15.requestPushedAnimation()
        local v294 = nil
        local v295 = nil
        if v288 == v3 then
            local l_attachment_0 = v289:WaitForChild("attachment")
            local v297 = CFrame.new(v4.Position, l_attachment_0.WorldPosition)
            local v298 = false
            l_LinearVelocity_1.Name = "knocked"
            l_LinearVelocity_1.VectorVelocity = v297.LookVector * 50
            l_LinearVelocity_1.Attachment0 = v4:FindFirstChildOfClass("Attachment")
            l_LinearVelocity_1.MaxForce = 65000
            l_LinearVelocity_1.Parent = v4
            v293:Play(0.2)
            do
                local l_v297_0, l_v298_0 = v297, v298
                v294 = v20.Heartbeat:Connect(function()
                    if l_v298_0 == false then
                        l_v298_0 = true
                        l_v297_0 = CFrame.new(v4.Position, (Vector3.new(l_attachment_0.WorldPosition.X, v4.Position.Y, l_attachment_0.WorldPosition.Z)))
                        l_LinearVelocity_1.VectorVelocity = l_v297_0.LookVector * 50
                        task.wait(0.1)
                        l_v298_0 = false
                    end
                end)
            end
        end
        v292.heatWave.Enabled = true
        v292.fire.Enabled = true
        v292.Parent = l_HumanoidRootPart_7
        v295 = v289.Destroying:Connect(function()
            v295:Disconnect()
            v295 = nil
            if v294 ~= nil then
                v294:Disconnect()
                v294 = nil
            end
            l_LinearVelocity_1:Destroy()
            if v288 == v3 then
                v293:Stop(0.2)
            end
            v292.heatWave.Enabled = false
            v292.fire.Enabled = false
            task.delay(1, function()
                v292:Destroy()
            end)
        end)
    end
    v0.healingParticles = function(v301) --[[ Line: 1935 ]] --[[ Name: healingParticles ]]
        -- upvalues: v24 (copy)
        local l_HumanoidRootPart_8 = v301:WaitForChild("HumanoidRootPart")
        local l_torso_7 = v301:WaitForChild("torso"):WaitForChild("torso")
        if l_torso_7:FindFirstChild("healingParticles") == nil then
            local v304 = v24:WaitForChild("healing"):Clone()
            v304.Name = "healingParticles"
            v304.Parent = l_torso_7
            v304.WorldCFrame = l_torso_7.CFrame + l_HumanoidRootPart_8.CFrame.LookVector * 1
            v304.light.Enabled = true
            v304.sparkles.Enabled = true
            v304.circles.Enabled = true
        end
    end
    v0.stopHealingParticles = function(v305) --[[ Line: 1968 ]] --[[ Name: stopHealingParticles ]]
        -- upvalues: v18 (copy)
        local l_Attachment_1 = v305:WaitForChild("torso"):WaitForChild("torso"):FindFirstChildOfClass("Attachment")
        if l_Attachment_1 ~= nil and l_Attachment_1.Name == "healingParticles" then
            l_Attachment_1.light.Enabled = false
            l_Attachment_1.sparkles.Enabled = false
            l_Attachment_1.circles.Enabled = false
            v18:AddItem(l_Attachment_1, 2)
            return
        else
            return
        end
    end
    v0.healedParticles = function(v307)
		local torsoFolder = v307:FindFirstChild("torso")
		if not torsoFolder then return end
		local actualTorso = torsoFolder:FindFirstChild("torso")
		if not actualTorso then return end

		local healedTemplate = v24:FindFirstChild("healed")
		if not healedTemplate then return end

		local v308 = healedTemplate:Clone()
		v308.Parent = actualTorso
		
		-- [FIX] Usar FindFirstChild para evitar crasheos si falta una partícula
		if v308:FindFirstChild("healingWave1") then v308.healingWave1:Emit(5) end
		if v308:FindFirstChild("healingWave2") then v308.healingWave2:Emit(5) end
		if v308:FindFirstChild("sparks") then v308.sparks:Emit(30) end
		if v308:FindFirstChild("starSparks") then v308.starSparks:Emit(20) end
		if v308:FindFirstChild("soundEffect") then v308.soundEffect:Play() end
		
		v18:AddItem(v308, 3)
		
		if v307 == v3 then
			v16.createImage("healedBorder", "rbxassetid://15902674337", Color3.fromRGB(0, 255, 0), 0, false)
			local v309 = v21:Create(v26, v44, {
				Size = v26.Size
			})
			local v310 = v21:Create(v27, v44, {
				TintColor = v27.TintColor
			})
			v26.Size = 0
			v27.TintColor = Color3.fromRGB(255, 255, 255)
			v309:Play()
			v310:Play()
			v16.removeImage("healedBorder", true, true)
		end
	end
        v0.createShield = function(v311, v312, v313)
        local v314 = v14[v311.Name]
        if v314 and v314:FindFirstChild("shieldHealth") then
            local l_shieldHealth_0 = v314.shieldHealth
            local torsoFolder = v311:FindFirstChild("torso")
            local l_torso_8 = torsoFolder and torsoFolder:FindFirstChild("torso")
            if not l_torso_8 then return end -- Si no tiene torso, cancelamos
            
            local v317 = v24:WaitForChild(v312):Clone()
            
            -- [FIX] Evitar WaitForChild en 'device' por si el personaje (como Sally Spectr) no lo tiene
            local l_device_0 = nil
            local arm1 = v313:FindFirstChild("arm1")
            if arm1 then
                l_device_0 = arm1:FindFirstChild("device")
            end
            
            local v319 = nil
            local v320 = nil
            v319 = l_shieldHealth_0:GetPropertyChangedSignal("Value"):Connect(function()
                if l_shieldHealth_0.Value > 0 then
                    v317.damaged:Play()
                    v317.brokenParticles:Emit(30)
                end
                v317.stun:Play()
            end)
            do
                local l_v319_0, l_v320_0 = v319, v320
                l_v320_0 = l_shieldHealth_0.Destroying:Connect(function()
                    l_v320_0:Disconnect()
                    l_v320_0 = nil
                    l_v319_0:Disconnect()
                    l_v319_0 = nil
                end)
                if l_device_0 and l_device_0:FindFirstChild("screen") then
                    l_device_0.screen.Color = Color3.fromRGB(0, 255, 0)
                end
                v317.Parent = l_torso_8
                if v317:FindFirstChild("brokenParticles") then
                    v317.brokenParticles.Enabled = false
                end
                v317.bubble.Enabled = true
                if v317:FindFirstChild("secondaryBubble") then
                    v317.secondaryBubble.Enabled = true
                end
                v317.enabled:Play()
                v317.used:Play()
            end
        end
    end
    v0.doShieldAction = function(v323, v324) --[[ Line: 2135 ]] --[[ Name: doShieldAction ]]
        -- upvalues: v3 (copy), v5 (copy), v4 (copy), v0 (ref), v32 (copy), v18 (copy)
        local _ = v323:WaitForChild("torso"):WaitForChild("torso"):WaitForChild(v324)
        if v324 == "waterShield" then
            if v323 == v3 and v5.FloorMaterial == Enum.Material.Air then
                local l_LinearVelocity_2 = Instance.new("LinearVelocity")
                local v327 = nil
                l_LinearVelocity_2.Name = "waterShieldBoost"
                l_LinearVelocity_2.VectorVelocity = Vector3.new(0, -165, 0, 0)
                l_LinearVelocity_2.Attachment0 = v4:FindFirstChildOfClass("Attachment")
                l_LinearVelocity_2.ForceLimitMode = Enum.ForceLimitMode.PerAxis
                l_LinearVelocity_2.MaxAxesForce = Vector3.new(0, 20000, 0, 0)
                l_LinearVelocity_2.Parent = v4
                v327 = v5:GetPropertyChangedSignal("FloorMaterial"):Connect(function() --[[ Line: 2170 ]]
                    -- upvalues: v5 (ref), v327 (ref), v0 (ref), v323 (copy), v32 (ref), v4 (ref), l_LinearVelocity_2 (copy)
                    if v5.FloorMaterial ~= Enum.Material.Air then
                        v327:Disconnect()
                        v327 = nil
                        v0.doShieldActionEffect(v323, "waterShield")
                        v32:FireServer("doShieldActionEffect")
                        
                        -- [MODIFICACIÓN] Detección de impacto contra EXE para potenciar salto
                        local bounceMultiplier = 1
                        local rayParams = RaycastParams.new()
                        rayParams.FilterDescendantsInstances = {v323} -- Ignorar al jugador
                        rayParams.FilterType = Enum.RaycastFilterType.Exclude
                        
                        -- Lanzar rayo hacia abajo para ver qué pisamos
                        local hitResult = workspace:Raycast(v4.Position, Vector3.new(0, -6, 0), rayParams)
                        
                        if hitResult and hitResult.Instance then
                            local hitModel = hitResult.Instance:FindFirstAncestorOfClass("Model")
                            if hitModel and hitModel:HasTag("exe") then
                                -- Impacto confirmado contra el Exe: Potenciar salto un 60%
                                bounceMultiplier = 1.6
                            end
                        end

                        local v328 = math.abs(v4.AssemblyLinearVelocity.Y)
                        -- Aplicar multiplicador al rebote
                        l_LinearVelocity_2.VectorVelocity = Vector3.new(0, v328 * 0.36 * bounceMultiplier, 0)
                        
                        task.delay(0.5, function() --[[ Line: 2196 ]]
                            -- upvalues: l_LinearVelocity_2 (ref)
                            l_LinearVelocity_2:Destroy()
                        end)
                    end
                end)
                return
            end
        elseif v324 == "fireShield" and v323 == v3 and v5.FloorMaterial == Enum.Material.Air then
            local l_LinearVelocity_3 = Instance.new("LinearVelocity")
            l_LinearVelocity_3.Name = "linearVelocity"
            l_LinearVelocity_3.VectorVelocity = v4.CFrame.LookVector * 150
            l_LinearVelocity_3.Attachment0 = v4:FindFirstChildOfClass("Attachment")
            l_LinearVelocity_3.MaxForce = 20000
            l_LinearVelocity_3.Parent = v4
            v0.doShieldActionEffect(v323, "fireShield")
            v32:FireServer("doShieldActionEffect")
            v18:AddItem(l_LinearVelocity_3, 0.25)
        end
    end
    v0.doShieldActionEffect = function(v330, v331) --[[ Line: 2238 ]] --[[ Name: doShieldActionEffect ]]
        -- upvalues: v20 (copy)
        local v332 = v330:WaitForChild("torso"):WaitForChild("torso"):WaitForChild(v331)
        local l_bubble_0 = v332:FindFirstChild("bubble")
        if l_bubble_0 ~= nil then
            local v334 = 40
            local v335 = false
            local v336 = nil
            if v331 == "waterShield" then
                v332.bounce:Play()
            elseif v331 == "fireShield" then
                v332.boost:Play()
                v332.brokenParticles:Emit(20)
            end
            l_bubble_0.Squash = NumberSequence.new(-v334 / 100, -v334 / 100)
            do
                local l_v334_0, l_v335_0, l_v336_0 = v334, v335, v336
                l_v336_0 = v20.RenderStepped:Connect(function() --[[ Line: 2285 ]]
                    -- upvalues: l_v335_0 (ref), l_v334_0 (ref), l_v336_0 (ref), l_bubble_0 (copy)
                    if l_v335_0 == false then
                        l_v335_0 = true
                        if l_v334_0 > 5 then
                            l_v334_0 = l_v334_0 - 5
                        else
                            l_v334_0 = 0
                            l_v336_0:Disconnect()
                            l_v336_0 = nil
                        end
                        if l_bubble_0 ~= nil then
                            l_bubble_0.Squash = NumberSequence.new(-l_v334_0 / 100, -l_v334_0 / 100)
                        end
                        task.wait(0.05)
                        l_v335_0 = false
                    end
                end)
            end
        end
    end
    v0.removeShield = function(v340, v341, v342)
	local _ = v14[v340.Name]
	local torsoMesh = v340:WaitForChild("torso", 5) and v340.torso:WaitForChild("torso", 5)
	if not torsoMesh then return end
	
	local v344 = torsoMesh:FindFirstChild(v342) -- Usar FindFirstChild evita yields infinitos
	
	if v341 and v341:FindFirstChild("arm1") and v341.arm1:FindFirstChild("device") then
		v341.arm1.device.screen.Color = Color3.fromRGB(255, 89, 89)
	end
	
	if v344 then
		-- Detener el bucle de sonido continuo
		if v344:FindFirstChild("enabled") then
			v344.enabled:Stop()
		end
		
		-- Destruir/Apagar las burbujas visuales inmediatamente
		if v344:FindFirstChild("bubble") then v344.bubble:Destroy() end
		if v344:FindFirstChild("secondaryBubble") then v344.secondaryBubble:Destroy() end
		
		-- Reparentar los sonidos de ruptura al torso para que terminen de sonar completos
		if v344:FindFirstChild("broken") then
			local sfx = v344.broken
			sfx.Parent = torsoMesh
			sfx:Play()
			task.delay(3, function() if sfx then sfx:Destroy() end end)
		end
		if v344:FindFirstChild("brokenB") then
			local sfxB = v344.brokenB
			sfxB.Parent = torsoMesh
			sfxB:Play()
			task.delay(3, function() if sfxB then sfxB:Destroy() end end)
		end
		
		-- Emitir partículas de estallido
		if v344:FindFirstChild("brokenParticles") then
			v344.brokenParticles.Enabled = true
			v344.brokenParticles:Emit(50)
		end
		
		-- Destruir el attachment local de forma segura tras emitir
		task.delay(0.5, function()
			if v344 and v344.Parent then
				v344:Destroy()
			end
		end)
	end
end
    v0.setCannonStartupParticles = function(v345) --[[ Line: 2375 ]] --[[ Name: setCannonStartupParticles ]]
        -- upvalues: v21 (copy), v39 (copy)
        local l_cannonMain_0 = v345:WaitForChild("cannonMain")
        local l_neon1_0 = v345:WaitForChild("neon1")
        local l_position_0 = l_cannonMain_0:WaitForChild("position")
        local v349 = v21:Create(v345.neon1, v39, {
            Color = Color3.fromRGB(248, 217, 109)
        })
        local v350 = nil
        v350 = l_neon1_0:GetPropertyChangedSignal("Color"):Connect(function() --[[ Line: 2392 ]]
            -- upvalues: l_neon1_0 (copy), v350 (ref), v349 (ref)
            if l_neon1_0.Color == Color3.fromRGB(0, 0, 0) then
                v350:Disconnect()
                v350 = nil
                v349:Cancel()
                v349 = nil
            end
        end)
        v349:Play()
        l_position_0.arcs.Enabled = true
        l_position_0.charging.Enabled = true
    end
    v0.setCannonChargedParticles = function(v351) --[[ Line: 2418 ]] --[[ Name: setCannonChargedParticles ]]
        local l_position_1 = v351:WaitForChild("cannonMain"):WaitForChild("position")
        l_position_1.arcs.Enabled = false
        l_position_1.charging.Enabled = false
        l_position_1.charged.Enabled = true
        l_position_1.charged:Emit(20)
    end
    v0.stopCannonParticles = function(v353) --[[ Line: 2436 ]] --[[ Name: stopCannonParticles ]]
        local l_cannonMain_1 = v353:WaitForChild("cannonMain")
        local l_neon1_1 = v353:WaitForChild("neon1")
        local l_position_2 = l_cannonMain_1:WaitForChild("position")
        l_neon1_1.Color = Color3.fromRGB(0, 0, 0)
        l_position_2.arcs.Enabled = false
        l_position_2.charging.Enabled = false
        l_position_2.charged.Enabled = false
    end
    v0.setArmCannonAboutToShootParticles = function(v357) --[[ Line: 2457 ]] --[[ Name: setArmCannonAboutToShootParticles ]]
        local l_torso_9 = v357:WaitForChild("torso"):WaitForChild("torso")
        v357:WaitForChild("arm1"):WaitForChild("armCannon"):WaitForChild("cannonMain"):WaitForChild("position").aboutToShoot:Emit(20)
        l_torso_9.cannonAboutToShoot:Play()
    end
    v0.setLaser = function(v359, v360, v361, v362, v363, v364, v365, v366, v367) --[[ Line: 2479 ]] --[[ Name: setLaser ]]
        -- upvalues: v23 (copy), v25 (copy), v21 (copy), v36 (copy), v18 (copy)
        local v368 = v23.laser:Clone()
        local v369 = v364 and v364:WaitForChild("HumanoidRootPart")
        local v370 = v369 and (v362 - v369.Position).Magnitude
        if v363 > 1000 then
            v363 = 1000
        end
        if v370 ~= nil and v370 >= 5 then
            v362 = v369.Position + Vector3.new(math.random(-1, 1), math.random(-1, 1), math.random(-1, 1))
        end
        v368.Color = v361
        v368.Size = Vector3.new(v360, v360, v363)
        v368.CFrame = CFrame.new(v359, v362) * CFrame.new(0, 0, -v363 / 2)
        v368.Parent = v25
        if v366 == false then
            local v371 = v21:Create(v368, v36, {
                Transparency = 1
            })
            local v372 = v21:Create(v368, v36, {
                Size = Vector3.new(v368.Size.X, 0, v368.Size.Z)
            })
            task.delay(v365, function() --[[ Line: 2525 ]]
                -- upvalues: v372 (copy), v371 (copy)
                v372:Play()
                v371:Play()
            end)
        else
            v368.Transparency = 1
        end
        if v367 == true then
            return v368
        else
            v18:AddItem(v368, 3)
            return
        end
    end
    v0.setCannonLaser = function(v373, v374, v375, v376, v377, v378, v379) --[[ Line: 2549 ]] --[[ Name: setCannonLaser ]]
        -- upvalues: v24 (copy), v0 (ref), v21 (copy), v40 (copy), v25 (copy), v3 (copy), v17 (copy), v18 (copy)
        local l_cannonMain_2 = v373:WaitForChild("arm1"):WaitForChild("armCannon"):WaitForChild("cannonMain")
        local l_position_3 = l_cannonMain_2:WaitForChild("position")
        local v382 = v24.cannonEffect:Clone()
        local v383 = v24.part:Clone()
        local v384 = v0.setLaser(l_position_3.WorldPosition, 0.4, Color3.fromRGB(255, 255, 150), v374, v375, v376, 0, v378, true)
        local v385 = v21:Create(l_cannonMain_2.light, v40, {
            Brightness = 0
        })
        v383.Parent = v25
        v383.Position = v374
        v382.Parent = v383
        v382.WorldPosition = v374
        if v378 ~= true then
            if v376 ~= nil and v376 ~= v3 and (v374 - v376.PrimaryPart.Position).Magnitude >= 5 then
                v374 = v376.PrimaryPart.Position
            end
            if v376 ~= nil and (v379 == true or not v17:HasTag(v376, "stunned")) then
                local l_Sound_2 = Instance.new("Sound")
                l_Sound_2.SoundId = "rbxassetid://" .. 8421058187
                l_Sound_2.Volume = 2
                l_Sound_2.PlaybackSpeed = 1.8
                l_Sound_2.RollOffMinDistance = 150
                l_Sound_2.Parent = v376.PrimaryPart
                task.delay(0.5, function() --[[ Line: 2614 ]]
                    -- upvalues: l_Sound_2 (copy)
                    l_Sound_2:Play()
                end)
                v18:AddItem(l_Sound_2, 1)
            end
            v382.sparks:Emit(1)
            v382.strikes:Emit(10)
            v382.soundEffect:Play()
            l_cannonMain_2.light.Brightness = 4
            l_cannonMain_2.light.Enabled = true
            v385:Play()
            task.delay(0.5, function() --[[ Line: 2640 ]]
                -- upvalues: v385 (ref), l_cannonMain_2 (copy)
                v385:Cancel()
                v385 = nil
                l_cannonMain_2.light.Enabled = false
            end)
            l_cannonMain_2.position.smoke.Enabled = true
            task.delay(0.7, function() --[[ Line: 2655 ]]
                -- upvalues: l_cannonMain_2 (copy)
                l_cannonMain_2.position.smoke.Enabled = false
            end)
        end
        v18:AddItem(v382, 5)
        if v377 == true then
            return v384
        else
            return
        end
    end
    v0.setZapperChargingParticles = function(v387) --[[ Line: 2673 ]] --[[ Name: setZapperChargingParticles ]]
        -- upvalues: v21 (copy), v39 (copy)
        local l_color_0 = v387:WaitForChild("color")
        local v389 = Color3.fromRGB(0, 0, 0)
        local v390 = Color3.fromRGB(0, 255, 255)
        for _, v392 in pairs(l_color_0:GetChildren()) do
            local v393 = v21:Create(v392, v39, {
                Color = v390
            })
            local v394 = nil
            do
                local l_v393_0, l_v394_0 = v393, v394
                l_v394_0 = v392:GetPropertyChangedSignal("Color"):Connect(function() --[[ Line: 2692 ]]
                    -- upvalues: v392 (copy), v389 (copy), v390 (copy), l_v393_0 (ref), l_v394_0 (ref)
                    if v392.Color == v389 or v392.Color == v390 then
                        l_v393_0:Cancel()
                        l_v393_0 = nil
                        l_v394_0:Disconnect()
                        l_v394_0 = nil
                    end
                end)
                l_v393_0:Play()
            end
        end
    end
    v0.setZapperChargedParticles = function(v397) --[[ Line: 2715 ]] --[[ Name: setZapperChargedParticles ]]
        local l_position_4 = v397:WaitForChild("barrel"):WaitForChild("position")
        l_position_4.charged.Enabled = true
        l_position_4.smallSparks.Enabled = false
        l_position_4.smallSparks:Emit(30)
    end
    v0.stopZapperParticles = function(v399) --[[ Line: 2731 ]] --[[ Name: stopZapperParticles ]]
        local l_position_5 = v399:WaitForChild("barrel"):WaitForChild("position")
        local l_color_1 = v399:WaitForChild("color")
        l_position_5.charged.Enabled = false
        l_position_5.smallSparks.Enabled = false
        for _, v403 in pairs(l_color_1:GetChildren()) do
            v403.Color = Color3.fromRGB(0, 0, 0)
        end
    end
    v0.setZapperLaser = function(v404, v405, v406, v407, v408, v409, v410) --[[ Line: 2754 ]] --[[ Name: setZapperLaser ]]
        -- upvalues: v24 (copy), v0 (ref), v21 (copy), v40 (copy), v25 (copy), v3 (copy), v17 (copy), v18 (copy)
        local l_barrel_0 = v404:WaitForChild("arm1"):WaitForChild("zapper").barrel
        local l_position_6 = l_barrel_0.position
        local v413 = v24.zapperEffect:Clone()
        local v414 = v24.part:Clone()
        local v415 = v0.setLaser(l_position_6.WorldPosition, 0.1, Color3.fromRGB(150, 255, 255), v405, v406, v407, 0, v409, true)
        local v416 = v21:Create(l_barrel_0.light, v40, {
            Brightness = 0
        })
        v414.Parent = v25
        v414.Position = v405
        v413.Parent = v414
        v413.WorldPosition = v405
        if v409 ~= true then
            if v407 ~= nil and v407 ~= v3 and (v405 - v407.PrimaryPart.Position).Magnitude >= 5 then
                v405 = v407.PrimaryPart.Position
            end
            if v407 ~= nil and (v410 == true or not v17:HasTag(v407, "stunned")) then
                local l_Sound_3 = Instance.new("Sound")
                l_Sound_3.SoundId = "rbxassetid://" .. 8421058187
                l_Sound_3.Volume = 2
                l_Sound_3.PlaybackSpeed = 1.8
                l_Sound_3.RollOffMinDistance = 150
                l_Sound_3.Parent = v407.PrimaryPart
                task.delay(0.5, function() --[[ Line: 2819 ]]
                    -- upvalues: l_Sound_3 (copy)
                    l_Sound_3:Play()
                end)
                v18:AddItem(l_Sound_3, 1)
            end
            l_barrel_0.light.Brightness = 4
            l_barrel_0.light.Enabled = true
            v416:Play()
            l_position_6.electricity:Emit(10)
            l_position_6.sparks:Emit(25)
            task.delay(0.5, function() --[[ Line: 2842 ]]
                -- upvalues: v416 (ref), l_barrel_0 (copy)
                v416:Cancel()
				v416 = nil
				if l_barrel_0  then
					if l_barrel_0:FindFirstChild("light") then
						l_barrel_0.light.Enabled = false
					end
				end
            end)
            v413.sparks:Emit(1)
            v413.strikes:Emit(10)
            v413.soundEffect:Play()
        end
        v18:AddItem(v413, 5)
        if v408 == true then
            return v415
        else
            return
        end
    end
    v0.setSelfDestructEffects = function(v418) --[[ Line: 2873 ]] --[[ Name: setSelfDestructEffects ]]
        local l_explosionAttachment_0 = v418:WaitForChild("torso"):WaitForChild("torso"):WaitForChild("explosionAttachment")
        l_explosionAttachment_0.explosion1:Emit(30)
        l_explosionAttachment_0.explosion4:Emit(50)
        l_explosionAttachment_0.explosion5:Emit(3)
        l_explosionAttachment_0.explosion2.Enabled = true
        l_explosionAttachment_0.explosion3.Enabled = true
        l_explosionAttachment_0.explosion4.Enabled = true
        task.delay(0.3, function() --[[ Line: 2897 ]]
            -- upvalues: l_explosionAttachment_0 (copy)
            l_explosionAttachment_0.explosion2.Enabled = false
            l_explosionAttachment_0.explosion3.Enabled = false
            l_explosionAttachment_0.explosion4.Enabled = false
        end)
    end
    v0.setGrappleProjectile = function(v420, v421, v422, v423, v424, v425) --[[ Line: 2909 ]] --[[ Name: setGrappleProjectile ]]
        -- upvalues: v24 (copy), v21 (copy), v40 (copy), v0 (ref), v25 (copy), v20 (copy), v3 (copy), v17 (copy), v18 (copy)
        local l_structure_0 = v420:WaitForChild("arm1"):WaitForChild("grapple"):WaitForChild("structure")
        local l_position_7 = l_structure_0:WaitForChild("position")
        local l_light_1 = l_structure_0:WaitForChild("light")
        local v429 = v24.cannonEffect:Clone()
        local v430 = v24.part:Clone()
        local v431 = v21:Create(l_light_1, v40, {
            Brightness = 0
        })
        local v432 = v423 ~= nil and v423:FindFirstChild("HumanoidRootPart") or nil
        local l_HumanoidRootPart_9 = v420:FindFirstChild("HumanoidRootPart")
        local v434 = v0.setLaser(l_position_7.WorldPosition, 0.15, Color3.fromRGB(0, 0, 0), v421, v422, v423, 1, v425, true)
        local _ = l_position_7.WorldPosition
        local _ = v421
        local v437 = nil
        local v438 = nil
        v430.Parent = v25
        v430.Position = v421
        v429.Parent = v430
        v429.WorldPosition = v421
        l_light_1.Brightness = 4
        l_light_1.Enabled = true
        v431:Play()
        v437 = v434.Destroying:Connect(function() --[[ Line: 2960 ]]
            -- upvalues: v437 (ref), v438 (ref)
            v437:Disconnect()
            v437 = nil
            v438:Disconnect()
            v438 = nil
        end)
        v438 = v20.RenderStepped:Connect(function() --[[ Line: 2974 ]]
            -- upvalues: v432 (copy), l_HumanoidRootPart_9 (copy), v421 (ref), v422 (ref), v434 (copy), l_position_7 (copy)
            if v432 ~= nil and l_HumanoidRootPart_9 ~= nil then
                v421 = l_HumanoidRootPart_9.Position
                v422 = (v432.Position - l_HumanoidRootPart_9.Position).Magnitude
                v434.Size = Vector3.new(0.15, 0.15, v422)
                v434.CFrame = CFrame.new(l_position_7.WorldPosition, v432.Position) * CFrame.new(0, 0, -v422 / 2)
            end
        end)
        if v425 ~= true then
            if v423 ~= nil and v423 ~= v3 and (v421 - v432.Position).Magnitude >= 3 then
                v421 = v432.Position
            end
            if v423 ~= nil and not v17:HasTag(v423, "stunned") then
                local l_Sound_4 = Instance.new("Sound")
                l_Sound_4.SoundId = "rbxassetid://" .. 8421058187
                l_Sound_4.Volume = 2
                l_Sound_4.PlaybackSpeed = 1.8
                l_Sound_4.RollOffMinDistance = 150
                l_Sound_4.Parent = v423.PrimaryPart
                task.delay(0.5, function() --[[ Line: 3023 ]]
                    -- upvalues: l_Sound_4 (copy)
                    l_Sound_4:Play()
                end)
                v18:AddItem(l_Sound_4, 1)
            end
            l_position_7.smoke.Enabled = true
            task.delay(0.3, function() --[[ Line: 3036 ]]
                -- upvalues: l_position_7 (copy)
                l_position_7.smoke.Enabled = false
            end)
        end
        l_position_7.electricity:Emit(7)
        l_position_7.smoke:Emit(5)
        l_position_7.specks:Emit(12)
        v18:AddItem(v429, 5)
        if v424 == true then
            return v434
        else
            return
        end
    end
    v0.setChargeSpindashEffect = function(v440) --[[ Line: 3061 ]] --[[ Name: setChargeSpindashEffect ]]
        -- upvalues: v17 (copy), v20 (copy)
        if not v17:HasTag(v440, "stunned") and not v17:HasTag(v440, "knocked") then
            local l_torso_10 = v440.torso
            local l_spindash_0 = l_torso_10:WaitForChild("spindash")
            local l_spindashHitbox_0 = l_torso_10:WaitForChild("spindashHitbox")
            local l_spindashChargeFrames_0 = l_torso_10:WaitForChild("spindashChargeFrames")
            local l_spindashEffects_0 = l_spindashHitbox_0:WaitForChild("spindashEffects")
            local v446 = nil
            local v447 = nil
            local v448 = nil
            local v449 = nil
            local v450 = 1
            local v451 = false
            local function v455(v452) --[[ Line: 3094 ]]
                -- upvalues: l_spindashChargeFrames_0 (copy)
                for _, v454 in pairs(l_spindashChargeFrames_0:GetChildren()) do
                    if v454.Name == "frame" .. v452 then
                        v454.Transparency = 0.5
                    else
                        v454.Transparency = 1
                    end
                end
            end
            l_spindashEffects_0.smoke.Enabled = true
            v446 = l_spindash_0:GetPropertyChangedSignal("Transparency"):Connect(function() --[[ Line: 3115 ]]
                -- upvalues: l_spindash_0 (copy), l_spindashEffects_0 (copy), v446 (ref), v447 (ref), v448 (ref), v449 (ref), v455 (ref)
                if l_spindash_0.Transparency ~= 0 then
                    l_spindashEffects_0.smoke.Enabled = false
                    v446:Disconnect()
                    v446 = nil
                    v447:Disconnect()
                    v447 = nil
                    v448:Disconnect()
                    v448 = nil
                    v449:Disconnect()
                    v449 = nil
                    v455(0)
                    v455 = nil
                end
            end)
            v447 = v17:GetInstanceAddedSignal("stunned"):Connect(function(v456) --[[ Line: 3151 ]]
                -- upvalues: v440 (copy), l_spindash_0 (copy)
                if v456 == v440 then
                    l_spindash_0.Transparency = 1.1
                end
            end)
            v448 = v17:GetInstanceAddedSignal("knocked"):Connect(function(v457) --[[ Line: 3161 ]]
                -- upvalues: v440 (copy), l_spindash_0 (copy)
                if v457 == v440 then
                    l_spindash_0.Transparency = 1.1
                end
            end)
            v449 = v20.RenderStepped:Connect(function() --[[ Line: 3171 ]]
                -- upvalues: v451 (ref), l_spindashChargeFrames_0 (copy), v450 (ref), v455 (ref)
                if v451 == false then
                    v451 = true
                    if l_spindashChargeFrames_0:FindFirstChild("frame" .. v450 + 1) then
                        v450 = v450 + 1
                    else
                        v450 = 1
                    end
                    v455(v450)
                    task.wait(0)
                    v451 = false
                end
            end)
            return
        else
            return
        end
    end
    v0.setSpindash = function(v458) --[[ Line: 3203 ]] --[[ Name: setSpindash ]]
        v458.torso:WaitForChild("spindash").Transparency = 0.5
    end
    v0.stopSpindash = function(v459) --[[ Line: 3215 ]] --[[ Name: stopSpindash ]]
        v459.torso:WaitForChild("spindash").Transparency = 1
    end
    v0.blindPlayer = function() --[[ Line: 3227 ]] --[[ Name: blindPlayer ]]
        -- upvalues: v27 (copy), v21 (copy), v41 (copy), v4 (copy), v20 (copy), v17 (copy), v3 (copy), v12 (copy), v5 (copy), v18 (copy)
        local l_Brightness_0 = v27.Brightness
        local v461 = v21:Create(v27, v41, {
            Brightness = l_Brightness_0
        })
        v27.Brightness = -2.5
        v461:Play()
        local l_LinearVelocity_4 = Instance.new("LinearVelocity")
        l_LinearVelocity_4.Name = "blindDebuff"
        l_LinearVelocity_4.Attachment0 = v4:FindFirstChildOfClass("Attachment")
        l_LinearVelocity_4.ForceLimitMode = Enum.ForceLimitMode.PerAxis
        l_LinearVelocity_4.MaxAxesForce = Vector3.new(20000, 0, 20000, 0)
        l_LinearVelocity_4.Parent = v4
        local v463 = false
        local v464 = 18
        local v465 = nil
        local v466 = nil
        v465 = l_LinearVelocity_4.Destroying:Connect(function() --[[ Line: 3267 ]]
            -- upvalues: v465 (ref), v466 (ref)
            v465:Disconnect()
            v465 = nil
            v466:Disconnect()
            v466 = nil
        end)
        v466 = v20.Stepped:Connect(function() --[[ Line: 3281 ]]
            -- upvalues: v463 (ref), v464 (ref), v17 (ref), v3 (ref), v12 (ref), l_LinearVelocity_4 (copy), v5 (ref)
            if v463 == false then
                v463 = true
                v464 = v464 + 1
                if not v17:HasTag(v3, "stunned") then
                    if v12:GetAttribute("isRunning") == false or v12:GetAttribute("canRun") == false then
                        l_LinearVelocity_4.VectorVelocity = v5.MoveDirection * 12
                    elseif v12:GetAttribute("isRunning") == true then
                        l_LinearVelocity_4.VectorVelocity = v5.MoveDirection * v464
                    end
                end
                task.wait(0.1)
                v463 = false
            end
        end)
        v18:AddItem(l_LinearVelocity_4, 4)
    end
	
	local activeTailsBeams = {}
    v0.syncTailsBeam = function(character, targetPos)
        if not character or not targetPos then return end
        local arm1 = character:FindFirstChild("arm1")
        local cannonMain = arm1 and arm1:FindFirstChild("armCannon") and arm1.armCannon:FindFirstChild("cannonMain")
        if not cannonMain then return end
        
        local beamData = activeTailsBeams[character]
        if not beamData then
            local beamPart = Instance.new("Part")
            beamPart.Name = "ContinuousBeam_" .. character.Name
            beamPart.Color = Color3.fromRGB(255, 255, 150)
            beamPart.Material = Enum.Material.Neon
            beamPart.Anchored = true
            beamPart.CanCollide = false
            beamPart.CanTouch = false
            beamPart.CanQuery = false
            beamPart.Parent = workspace
            
            local light = Instance.new("PointLight")
            light.Color = Color3.fromRGB(255, 255, 150)
            light.Range = 25
            light.Brightness = 4
            light.Parent = cannonMain

            -- [NUEVO] Luz en el punto de impacto
            local impactLightPart = Instance.new("Part")
            impactLightPart.Name = "ImpactLight_" .. character.Name
            impactLightPart.Transparency = 1
            impactLightPart.Anchored = true
            impactLightPart.CanCollide = false
            impactLightPart.CanQuery = false
            impactLightPart.Size = Vector3.new(1,1,1)
            impactLightPart.Parent = workspace

            local impactLight = Instance.new("PointLight")
            impactLight.Color = Color3.fromRGB(255, 255, 150)
            impactLight.Range = 15
            impactLight.Brightness = 3
            impactLight.Parent = impactLightPart
            
            local fireSound = Instance.new("Sound")
            fireSound.SoundId = "rbxassetid://8421058187"
            fireSound.Volume = 2
            fireSound.Looped = false
            fireSound.Parent = cannonMain
            fireSound:Play()
            
            beamData = {
                part = beamPart,
                light = light,
                sound = fireSound,
                impactLightPart = impactLightPart,
                targetPos = targetPos,
                lastUpdate = tick(),
                connection = nil
            }
            activeTailsBeams[character] = beamData
            
            -- [FIX GLOBAL] Mantiene el rayo pegado al cañón a 60fps
            beamData.connection = game:GetService("RunService").RenderStepped:Connect(function()
                -- Límite ampliado a 0.5s para ignorar caídas de red
                if not character.Parent or not cannonMain.Parent or tick() - beamData.lastUpdate > 0.5 then
                    if beamData.connection then beamData.connection:Disconnect() end
                    if beamData.part then beamData.part:Destroy() end
                    if beamData.light then beamData.light:Destroy() end
                    if beamData.sound then beamData.sound:Destroy() end
                    if beamData.impactLightPart then beamData.impactLightPart:Destroy() end
                    activeTailsBeams[character] = nil
                    return
                end
                
                local dist = (beamData.targetPos - cannonMain.Position).Magnitude
                beamData.part.Size = Vector3.new(0.6, 0.6, dist)
                beamData.part.CFrame = CFrame.lookAt(cannonMain.Position, beamData.targetPos) * CFrame.new(0, 0, -dist / 2)
                
                if beamData.impactLightPart then
                    beamData.impactLightPart.Position = beamData.targetPos
                end
            end)
        end
        
        beamData.targetPos = targetPos
        beamData.lastUpdate = tick()
    end
	
	
	
	
v0.dazePlayer = function() --[[ Line: 3320 ]] --[[ Name: dazePlayer ]]
        -- upvalues: v26 (copy), v21 (copy), v42 (copy), v27 (ref)
        
        -- [FIX CRÍTICO] Restaurar Brillo
        -- Usamos el ColorCorrection (v27) para devolver la luz a la normalidad.
        local restoreBrightness = v21:Create(v27, v42, {
            Brightness = 0
        })
        restoreBrightness:Play()

        -- [FIX CRÍTICO] Restaurar Desenfoque (Blur)
        -- Forzamos el destino a 0 para asegurar que el jugador recupere la nitidez.
        -- Aumentamos el impacto inicial a 20 para el efecto de "shock" antes de desvanecerse.
        v26.Size = 20 
        
        local restoreBlur = v21:Create(v26, v42, {
            Size = 0
        })
        restoreBlur:Play()
        
        -- Red de seguridad: Asegurar limpieza después del tiempo del tween (v42 es aprox 1s)
        task.delay(1.1, function()
            if v26 then v26.Size = 0 end
            if v27 then v27.Brightness = 0 end
        end)
    end
    v0.electrocutePlayer = function(v469, v470) --[[ Line: 3336 ]] --[[ Name: electrocutePlayer ]]
        -- upvalues: v26 (copy), v27 (copy), v24 (copy), v21 (copy), v41 (copy), v3 (copy), v4 (copy), v20 (copy), v17 (copy), v12 (copy), v5 (copy), v18 (copy)
        local l_HumanoidRootPart_10 = v469:WaitForChild("HumanoidRootPart")
        local l_Size_2 = v26.Size
        local l_Saturation_0 = v27.Saturation
        local l_LinearVelocity_5 = Instance.new("LinearVelocity")
        local v475 = v24.electricity:Clone()
        local v476 = 4
        local v477 = false
        local v478 = 8
        local v479 = v21:Create(v26, v41, {
            Size = l_Size_2
        })
        local v480 = v21:Create(v27, v41, {
            Saturation = l_Saturation_0
        })
        local v481 = nil
        local v482 = nil
        local v483 = nil
        if v470 == true then
            v476 = 3
            v478 = 10
        end
        if v3 == v469 then
            v27.Saturation = -1
            v26.Size = 10
            v479:Play()
            v480:Play()
        end
        v475.Parent = l_HumanoidRootPart_10
        v475.Enabled = true
        v475:Emit(40)
        l_LinearVelocity_5.Name = "electricDebuff"
        l_LinearVelocity_5.Attachment0 = l_HumanoidRootPart_10:FindFirstChildOfClass("Attachment")
        l_LinearVelocity_5.ForceLimitMode = Enum.ForceLimitMode.PerAxis
        l_LinearVelocity_5.MaxAxesForce = Vector3.new(20000, 0, 20000, 0)
        l_LinearVelocity_5.Parent = l_HumanoidRootPart_10
        v481 = v4.ChildAdded:Connect(function(v484) --[[ Line: 3413 ]]
            if v484.Name == "lunge" or v484.Name == "lungeSlowdown" then
                v484.Enabled = false
            end
        end)
        for _, v486 in pairs(v4:GetChildren()) do
            if v486.Name == "lunge" or v486.Name == "lungeSlowdown" then
                v486.Enabled = false
            end
        end
        v482 = l_LinearVelocity_5.Destroying:Connect(function() --[[ Line: 3435 ]]
            -- upvalues: v482 (ref), v483 (ref), v481 (ref), v4 (ref), v475 (copy)
            v482:Disconnect()
            v482 = nil
            v483:Disconnect()
            v483 = nil
            v481:Disconnect()
            v481 = nil
            for _, v488 in pairs(v4:GetChildren()) do
                if v488.Name == "lunge" or v488.Name == "lungeSlowdown" then
                    v488.Enabled = true
                end
            end
            v475.Enabled = false
            task.delay(1, function() --[[ Line: 3467 ]]
                -- upvalues: v475 (ref)
                v475:Destroy()
            end)
        end)
        v483 = v20.Stepped:Connect(function() --[[ Line: 3474 ]]
            -- upvalues: v477 (ref), v478 (ref), v17 (ref), v3 (ref), v12 (ref), l_LinearVelocity_5 (copy), v5 (ref)
            if v477 == false then
                v477 = true
                v478 = v478 + 1
                if not v17:HasTag(v3, "stunned") then
                    if v12:GetAttribute("isRunning") == false or v12:GetAttribute("canRun") == false then
                        l_LinearVelocity_5.VectorVelocity = v5.MoveDirection * 12
                    elseif v12:GetAttribute("isRunning") == true then
                        l_LinearVelocity_5.VectorVelocity = v5.MoveDirection * v478
                    end
                end
                task.wait(0.08)
                v477 = false
            end
        end)
        v18:AddItem(l_LinearVelocity_5, v476)
    end
    v0.tweenFlashbangPosition = function(v489, v490, v491) --[[ Line: 3513 ]] --[[ Name: tweenFlashbangPosition ]]
        -- upvalues: v21 (copy)
        local v492 = TweenInfo.new(v491 / 50, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
        v21:Create(v489.neon, v492, {
            CFrame = v490 * CFrame.Angles(1.5707963267948966, 0, 0)
        }):Play()
    end
    v0.shootTurret = function(v493) --[[ Line: 3523 ]] --[[ Name: shootTurret ]]
        local l_attachment_1 = v493:WaitForChild("hole").attachment
        l_attachment_1.strike:Emit(3)
        l_attachment_1.sparks:Emit(8)
    end
    v0.repairTurret = function(v495) --[[ Line: 3537 ]] --[[ Name: repairTurret ]]
        v495:WaitForChild("base").electricity:Emit(2)
    end
    v0.damageTurret = function(v496) --[[ Line: 3547 ]] --[[ Name: damageTurret ]]
        local l_base_0 = v496.base
        l_base_0.damaged:Play()
        l_base_0.repaired:Play()
        l_base_0.smoke:Emit(3)
        l_base_0.electricity:Emit(5)
    end
    v0.explodeTurret = function(v498) --[[ Line: 3564 ]] --[[ Name: explodeTurret ]]
        local l_base_1 = v498:WaitForChild("base")
        l_base_1.shot:Destroy()
        l_base_1.destroyed:Play()
        l_base_1.fireSound:Play()
        l_base_1.attachment.explosion:Emit(10)
        l_base_1.attachment.specks:Emit(30)
        l_base_1.electricity:Emit(12)
        l_base_1.fire.Enabled = true
        l_base_1.smoke.Enabled = true
        task.delay(10, function() --[[ Line: 3587 ]]
			-- upvalues: l_base_1 (copy)
			pcall(function()
				if l_base_1.fireSound then
					l_base_1.fireSound:Stop();
				end
				if l_base_1.fire then
					l_base_1.fire.Enabled = false
				end 
				if l_base_1.smoke then
					l_base_1.smoke.Enabled = false
				end 
			end) 
        end)
        for _, v501 in pairs(v498:GetDescendants()) do
            if v501.ClassName == "MeshPart" then
                v501.Material = Enum.Material.CorrodedMetal
                v501.MaterialVariant = "rustyMetal"
            end
        end
    end
    v0.createKnockback = function(v502, v503, v504)
	for _, v506 in pairs(v4:GetChildren()) do
		if v506.ClassName == "LinearVelocity" then
			v506:Destroy()
		end
	end
	local l_LinearVelocity_6 = Instance.new("LinearVelocity")
	l_LinearVelocity_6.Name = "knockback"
	l_LinearVelocity_6.Attachment0 = v4:FindFirstChildOfClass("Attachment")
	l_LinearVelocity_6.ForceLimitMode = Enum.ForceLimitMode.PerAxis
	l_LinearVelocity_6.MaxAxesForce = Vector3.new(20000, 0, 20000, 0)
	l_LinearVelocity_6.VectorVelocity = v502
	l_LinearVelocity_6.Parent = v4
	local l_Attachment_2 = v4:FindFirstChildOfClass("Attachment")
	local l_AlignOrientation_0 = Instance.new("AlignOrientation")
	l_AlignOrientation_0.Name = "knockbackOrientation"
	l_AlignOrientation_0.Mode = Enum.OrientationAlignmentMode.OneAttachment
	l_AlignOrientation_0.RigidityEnabled = true
	
	-- [SOLUCIÓN FIX ROTACIÓN]
	l_Attachment_2.Orientation = Vector3.new(0, 0, 0) -- Reseteamos por si venía corrupto de otro script
	l_AlignOrientation_0.CFrame = v4.CFrame.Rotation
	
	l_AlignOrientation_0.Attachment0 = l_Attachment_2
	l_AlignOrientation_0.Parent = v4
	task.delay(v503, function()
		l_LinearVelocity_6:Destroy()
		l_AlignOrientation_0:Destroy()
	end)
        local v510 = 0
        local v511 = false
        local v512 = nil
        v512 = v20.Heartbeat:Connect(function() --[[ Line: 3676 ]]
            -- upvalues: v511 (ref), v510 (ref), l_LinearVelocity_6 (copy), v504 (copy), v512 (ref)
            if v511 == false then
                v511 = true
                v510 = v510 + 1
                if l_LinearVelocity_6 ~= nil then
                    local l_l_LinearVelocity_6_0 = l_LinearVelocity_6
                    l_l_LinearVelocity_6_0.VectorVelocity = l_l_LinearVelocity_6_0.VectorVelocity * v504
                end
                if v510 >= 9 then
                    v512:Disconnect()
                    v512 = nil
                end
                task.wait(0.1)
                v511 = false
            end
        end)
    end
    v0.replicateWaterSplashEffect = function(v514) --[[ Line: 3712 ]] --[[ Name: replicateWaterSplashEffect ]]
        -- upvalues: v23 (copy), v18 (copy)
        local v515 = v23.water:Clone()
        v515.CFrame = v514
        v515.Parent = workspace
        v515.hardFall:Play()
        v515.splash:Emit(15)
        v18:AddItem(v515, 2)
    end
    v0.replicateWaterRippleEffect = function(v516) --[[ Line: 3731 ]] --[[ Name: replicateWaterRippleEffect ]]
        -- upvalues: v17 (copy), v24 (copy)
        local v517 = RaycastParams.new()
        v517.FilterType = Enum.RaycastFilterType.Exclude
        v517.FilterDescendantsInstances = {
            v516, 
            v17:GetTagged("morphed")
        }
        local v518 = workspace:Raycast(v516.PrimaryPart.Position + Vector3.new(0, 5, 0, 0), Vector3.new(-0, -10, -0, -0), v517)
        if v518 ~= nil then
            local v519 = nil
            if v518.Instance:FindFirstChild(v516.Name .. "'s water ripple") == nil then
                v519 = v24.waterRipple:Clone()
                v519.Parent = v518.Instance
            else
                v519 = v518.Instance[v516.Name .. "'s water ripple"]
            end
            v519.WorldPosition = v518.Position
            v519.ripple:Emit(2)
        end
    end
    v0.replicateMoveWaterEffect = function(v520) --[[ Line: 3769 ]] --[[ Name: replicateMoveWaterEffect ]]
        -- upvalues: v17 (copy), v23 (copy), v18 (copy)
        local v521 = RaycastParams.new()
        v521.FilterType = Enum.RaycastFilterType.Exclude
        v521.FilterDescendantsInstances = {
            v520, 
            v17:GetTagged("morphed")
        }
        local v522 = workspace:Raycast(v520.PrimaryPart.Position + Vector3.new(0, 5, 0), Vector3.new(-0, -10, -0), v521)
        if v522 ~= nil then
            local v523 = v23.water:Clone()
            v523.Position = v522.Position
            v523.Parent = v522.Instance
            v523.softFall.PlaybackSpeed = math.random(80, 120) / 100
            v523.softFall:Play()
            v523.splash:Emit(4)
            v18:AddItem(v523, 1)
        end
    end
	
	v0.activateAmyBoostGhost = function(targetCharacter)
		if not targetCharacter then return end
		if activeBoostGhosts[targetCharacter] then return end
		activeBoostGhosts[targetCharacter] = true

		task.spawn(function()
			local runService = game:GetService("RunService")
			while activeBoostGhosts[targetCharacter] and targetCharacter and targetCharacter.Parent do
				local hrp = targetCharacter:FindFirstChild("HumanoidRootPart")
				if hrp and hrp.AssemblyLinearVelocity.Magnitude > 2 then
					local ghostFolder = Instance.new("Folder")
					ghostFolder.Name = "AmySpeedGhost"
					ghostFolder.Parent = workspace.CurrentCamera

					local ghostParts = {}

					for _, part in ipairs(targetCharacter:GetDescendants()) do
						if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" and part.Transparency < 1 then
							-- [OPTIMIZACIÓN 1]: Ignorar partes diminutas (detalles, uniones, accesorios pequeños)
							-- que nadie ve en un fantasma veloz y que solo causan lag al clonarse.
							if part.Size.Magnitude < 1.1 then
								continue
							end

							local wasArchivable = part.Archivable
							part.Archivable = true
							local clone = part:Clone()
							part.Archivable = wasArchivable

							if clone then
								-- Limpiar hijos innecesarios (partículas, efectos, scripts) de inmediato
								clone:ClearAllChildren()

								clone.Anchored = true
								clone.CanCollide = false
								clone.CanTouch = false
								clone.CanQuery = false
								clone.CFrame = part.CFrame
								clone.Transparency = 0.6
								if clone:IsA("MeshPart") then
									clone.TextureID = part.TextureID
								end
								clone.Parent = ghostFolder
								table.insert(ghostParts, clone)
							end
						end
					end

					-- [OPTIMIZACIÓN 2]: Reemplazar TweenService por un loop de desvanecimiento manual extremadamente ligero.
					-- Evitamos crear 200+ instancias de Tween por segundo en el Scheduler de Roblox.
					task.spawn(function()
						local duration = 0.5
						local startTime = tick()
						while tick() - startTime < duration do
							local dt = runService.RenderStepped:Wait()
							local elapsed = tick() - startTime
							local alpha = elapsed / duration
							local currentTrans = 0.6 + (alpha * 0.4)

							for i = #ghostParts, 1, -1 do
								local part = ghostParts[i]
								if part and part.Parent then
									part.Transparency = currentTrans
								else
									table.remove(ghostParts, i)
								end
							end
						end
						if ghostFolder and ghostFolder.Parent then
							ghostFolder:Destroy()
						end
					end)
				end
				task.wait(0.09) -- [OPTIMIZACIÓN 3]: Intervalo balanceado para spawnear menos fantasmas por segundo
			end
		end)
	end

	v0.deactivateAmyBoostGhost = function(targetCharacter)
		if targetCharacter then
			activeBoostGhosts[targetCharacter] = nil
		end
	end
	
	v0.setPeelOutEffects = function(char, state)
		if not char then return end
		
		-- Limpieza previa
		if peelOutLoops[char] then
			peelOutLoops[char]:Disconnect()
			peelOutLoops[char] = nil
		end
		
		local root = char:FindFirstChild("HumanoidRootPart")
		if not root then return end
		
		-- Referencias a efectos (Crear si no existen)
		local light = root:FindFirstChild("PeelOutLight")
		local aura = root:FindFirstChild("PeelOutAura")
		
		if state == "off" then
			if light then light:Destroy() end
			if aura then aura:Destroy() end
			return
		end

		if not light then
			light = Instance.new("PointLight")
			light.Name = "PeelOutLight"
			light.Color = Color3.fromRGB(0, 150, 255)
			light.Range = 0
			light.Brightness = 0
			light.Parent = root
		end
		
		if not aura then
			aura = Instance.new("ParticleEmitter")
			aura.Name = "PeelOutAura"
			aura.Texture = "rbxassetid://243098098"
			aura.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
				ColorSequenceKeypoint.new(0.5, Color3.fromRGB(50, 150, 255)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 50, 255))
			})
			aura.Size = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 4),
				NumberSequenceKeypoint.new(1, 0)
			})
			aura.Transparency = NumberSequence.new(0.3, 1)
			aura.Lifetime = NumberRange.new(0.1, 0.3)
			aura.LightEmission = 1
			aura.LockedToPart = true -- Importante para que siga al jugador
			aura.Parent = root
		end
		
		-- Lógica de Animación
		local startTime = tick()
		
		peelOutLoops[char] = game:GetService("RunService").RenderStepped:Connect(function()
			if not char.Parent or not root.Parent then
				if peelOutLoops[char] then peelOutLoops[char]:Disconnect() end
				return
			end
			
			if state == "charge" then
				-- Aumentar intensidad durante 3 segundos
				local elapsed = tick() - startTime
				local progress = math.clamp(elapsed / 2.8, 0, 1)
				
				aura.Rate = 150 * progress
				aura.Speed = NumberRange.new(5 * progress)
				light.Range = 25 * progress
				light.Brightness = 4 * progress
				
			elseif state == "dash" then
				-- Intensidad máxima constante
				aura.Rate = 250
				aura.Speed = NumberRange.new(10)
				aura.LockedToPart = false -- Dejar rastro al correr
				light.Range = 25
				light.Brightness = 5
			end
		end)
	end
	
	v0.setSilverThrowVelocity = function(velocityVector)
        -- Limpiar fuerzas anteriores para evitar conflictos
        for _, obj in pairs(v4:GetChildren()) do
            if obj.ClassName == "LinearVelocity" or obj.ClassName == "BodyVelocity" then
                obj:Destroy()
            end
        end

        local vel = Instance.new("LinearVelocity")
        vel.Name = "SilverThrowPhysics"
        vel.Attachment0 = v4:FindFirstChildOfClass("Attachment")
        vel.ForceLimitMode = Enum.ForceLimitMode.PerAxis
        -- Fuerza muy alta en X/Z para vencer fricción, Y normal para gravedad
        vel.MaxAxesForce = Vector3.new(100000, 50000, 100000) 
        vel.VectorVelocity = velocityVector
        vel.Parent = v4
        
        -- Duración corta del impulso (suficiente para lanzarlo lejos)
        -- Luego se borra para que la gravedad y la física normal (caída) tomen control
        v18:AddItem(vel, 0.4) 
    end

	
end
return v0