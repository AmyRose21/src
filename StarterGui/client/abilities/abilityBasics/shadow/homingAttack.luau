-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local v0 = {}
v0.setHomingAttack = function(v1, _, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, _, _, v16, v17, v18, v19, v20, v21, v22, _, _, v25) --[[ Line: 3 ]] --[[ Name: setHomingAttack ]]
    -- upvalues: v0 (copy)
    local l_bind_0 = v25:WaitForChild("bind")
    local _ = TweenInfo.new(0.125, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
    local v28 = v10.createMobileButton("cancelHomingAttack", "shadowHomingAttack", "button3", false, nil, true)
    local l_actionText_0 = v25:WaitForChild("actionText")
    local l_bind_1 = l_actionText_0.bind
    local v31 = nil
    local v32 = nil
    local v33 = nil
    local v34 = nil
    local v35 = nil
    local v36 = nil
    local v37 = nil
    local v38 = nil
	local CollectionService = game:GetService("CollectionService")
    v28.button.message.Text = "CANCEL"
	
	-- [SHADY MODE] Helper mejorado para encontrar objetivos válidos
	local function getNearestExeTarget(rootPart)
		local nearest = nil
		local minDst = 150 -- Rango máximo de detección para Shady
		
		for _, target in pairs(CollectionService:GetTagged("exe")) do
			-- Verificamos que el objetivo sea un Modelo, tenga HumanoidRootPart y no sea el propio jugador
			if target and target:IsA("Model") and target ~= rootPart.Parent then
				local targetHrp = target:FindFirstChild("HumanoidRootPart")
				local targetHum = target:FindFirstChild("Humanoid")
				
				-- Solo targetear si tiene vida y HRP
				if targetHrp and targetHum and targetHum.Health > 0 then
					local dist = (targetHrp.Position - rootPart.Position).Magnitude
					if dist < minDst then
						minDst = dist
						nearest = targetHrp
					end
				end
			end
		end
		return nearest
	end

    v0.homingAttack = function(v39) --[[ Line: 53 ]] --[[ Name: homingAttack ]]
        -- upvalues: v12 (copy), v19 (copy), v7 (copy), v5 (copy), v0 (ref), v22 (copy)
        if v39 == Enum.UserInputState.Begin and v12.checkForCooldowns(v19, "shadowHomingAttackCooldown") == false and v7.boost[1]:GetAttribute("active") == false then
            if v5.FloorMaterial ~= Enum.Material.Air then
                v0.callHomingAttack()
            else
                v0.callHomingAttack(true)
            end
            v12.secureLocalCooldowns(v19, "shadowHomingAttackCooldown")
            v22:FireServer("homingAttack")
        end
    end
    
    v0.cancelHomingAttack = function() --[[ Line: 80 ]] --[[ Name: cancelHomingAttack ]]
        -- upvalues: v10 (copy), l_bind_0 (copy), v6 (copy), l_actionText_0 (copy), v28 (copy), v22 (copy), v7 (copy), v8 (copy), v18 (copy), v4 (copy), v35 (ref), v36 (ref), v37 (ref), v11 (copy)
        local v40 = v10.getJumpButton()
        if v40 ~= nil then
            v40.icon.ImageColor3 = Color3.fromRGB(255, 255, 255)
        end
        l_bind_0.Visible = false
        v6:SetAttribute("canMove", true)
        l_actionText_0.Visible = false
        l_bind_0.bind.Visible = true
        l_bind_0.dualBind.Visible = false
        v28.Visible = false
        v22:FireServer("cancelHomingAttack")
        v7.homingAttack[1].abilityText.Text = ""
        v7.homingAttack[1]:SetAttribute("active", false)
        v8.homingAttack:Stop(0.2)
        v18:UnbindAction("attackTarget")
        v18:UnbindAction("cancelHomingAttack")
        if v4:FindFirstChild("attackBoost") then
            v4.attackBoost:Destroy()
        end
        if v35 ~= nil then
            v35:Disconnect()
            v35 = nil
        end
        if v36 ~= nil then
            v36:Disconnect()
            v36 = nil
        end
        if v37 ~= nil then
            v37:Disconnect()
            v37 = nil
        end
        v11.deactivateShiftLock()
        v11.deactivateLookAtMouse()
        if v4:FindFirstChild("liftBoost") then
            v4.liftBoost:Destroy()
        end
		if v4:FindFirstChild("liftBoostAttack") then
			v4.liftBoostAttack:Destroy()
		end
		
		-- [SHADY MODE] Limpiar loop de rastreo si existe
		if v34 then
			v34:Disconnect()
			v34 = nil
		end
    end
    
    local function v48(v41, v42, v43) --[[ Line: 171 ]] --[[ Name: attackTarget ]]
        -- upvalues: v35 (ref), v36 (ref), v37 (ref), l_bind_0 (copy), v28 (copy), v10 (copy), v11 (copy), v4 (copy), v7 (copy), v18 (copy), v22 (copy), v8 (copy), v13 (copy)
        if v41 == "attackTarget" and v42 == Enum.UserInputState.Begin then
            if v35 ~= nil then
                v35:Disconnect()
                v35 = nil
            end
            if v36 ~= nil then
                v36:Disconnect()
                v36 = nil
            end
            if v37 ~= nil then
                v37:Disconnect()
                v37 = nil
            end
            l_bind_0.Visible = false
            v28.Visible = false
            local v44 = v10.getJumpButton()
            local v45 = v11.activateLookAtMouseOnce(true)
            local _ = v4.Position
            local l_liftBoost_0 = v4:FindFirstChild("liftBoost")
            if v44 ~= nil then
                v44.icon.ImageColor3 = Color3.fromRGB(255, 255, 255)
            end
            v7.homingAttack[1]:SetAttribute("active", false)
            v18:UnbindAction("attackTarget")
            v18:UnbindAction("cancelHomingAttack")
            v22:FireServer("homingAttackState", "attacking")
            v8.homingAttack:Play(0.1, nil, 1.5)
            v8.homingAttackStartUp:Stop(0.1)
            v11.deactivateShiftLock()
            v11.deactivateLookAtMouse()
			
			if not l_liftBoost_0 then
				l_liftBoost_0 = Instance.new("LinearVelocity")
				l_liftBoost_0.Parent = v4
			end
			
            l_liftBoost_0.Name = "liftBoostAttack"
            l_liftBoost_0.Enabled = true
            
            -- [SHADY MODE BUFF] Aumento de velocidad de movimiento
            local homingSpeed = 130
			local isShady = v4.Parent:GetAttribute("IsShady")
			
			if isShady then
			    homingSpeed = 195 -- 130 * 1.5 (50% más rápido)
			end
            
            l_liftBoost_0.VectorVelocity = v45.LookVector * homingSpeed
            l_liftBoost_0.Attachment0 = v4:FindFirstChildOfClass("Attachment")
            l_liftBoost_0.ForceLimitMode = Enum.ForceLimitMode.Magnitude
            l_liftBoost_0.MaxForce = 20000
            
			if isShady then
				-- Loop teledirigido para Shady (con velocidad aumentada)
				v34 = game:GetService("RunService").RenderStepped:Connect(function()
					local targetPart = getNearestExeTarget(v4)
					if targetPart then
						local direction = (targetPart.Position - v4.Position).Unit
						l_liftBoost_0.VectorVelocity = direction * homingSpeed
						v4.CFrame = CFrame.lookAt(v4.Position, targetPart.Position)
					end
				end)
			end
			
			if v43 == true then
                l_liftBoost_0.VectorVelocity = v4.CFrame.LookVector * homingSpeed
            else
                v11.activateLookAtMouseOnce(false)
            end
            v13:AddItem(l_liftBoost_0, 0.5)
        end
    end
    
    local function v51(v49, v50) --[[ Line: 275 ]] --[[ Name: cancelHomingAttackBind ]]
        -- upvalues: v0 (ref)
        if v49 == "cancelHomingAttack" and v50 == Enum.UserInputState.Begin then
            v0.cancelHomingAttack()
        end
    end
    
    v0.callHomingAttack = function(v52) --[[ Line: 284 ]] --[[ Name: callHomingAttack ]]
        -- upvalues: v10 (copy), v6 (copy), l_actionText_0 (copy), l_bind_1 (copy), v9 (copy), v36 (ref), v48 (copy), v37 (ref), v28 (copy), v0 (ref), v18 (copy), v51 (copy), v7 (copy), l_bind_0 (copy), v11 (copy), v35 (ref), v1 (copy), v4 (copy), v5 (copy), v8 (copy)
        local v53 = v10.getJumpButton()
        local l_LinearVelocity_0 = Instance.new("LinearVelocity")
        local v55 = nil
        v6:SetAttribute("canMove", false)
        if v6:GetAttribute("currentActiveDevice") ~= "mobile" then
            l_actionText_0.Visible = true
            if v6:GetAttribute("currentActiveDevice") == "computer" then
                l_bind_1.Image = "rbxassetid://" .. v9.requestAsset("bindIcons", "Q")
            elseif v6:GetAttribute("currentActiveDevice") == "xbox" then
                l_bind_1.Image = "rbxassetid://" .. v9.requestAsset("bindIcons", "ButtonB")
            elseif v6:GetAttribute("currentActiveDevice") == "playstation" then
                l_bind_1.Image = "rbxassetid://" .. v9.requestAsset("bindIcons", "ButtonCircle")
            end
        end
		
		-- [SOLUCIÓN MÓVIL]
        if v53 ~= nil then
            v53.Visible = true
            v53.icon.ImageColor3 = Color3.fromRGB(0, 255, 0)
			
			if v36 then v36:Disconnect() v36 = nil end
			
            v36 = v53.MouseButton1Click:Connect(function() 
                v48("attackTarget", Enum.UserInputState.Begin, true)
            end)
        end
		
        v37 = v28.button.MouseButton1Click:Connect(function() --[[ Line: 338 ]]
            -- upvalues: v0 (ref)
            if Enum.UserInputState.Begin == Enum.UserInputState.Begin then
                v0.cancelHomingAttack()
            end
        end)
        v28.Visible = true
        v18:BindActionAtPriority("cancelHomingAttack", v51, false, 2002, Enum.KeyCode.Q, Enum.KeyCode.ButtonB)
        v7.homingAttack[1]:SetAttribute("active", true)
		
		-- [SOLUCIÓN MÓVIL] Activar ShiftLock para apuntar
        if v6:GetAttribute("currentActiveDevice") ~= "mobile" then
            l_bind_0.Visible = true
            v11.activateLookAtMouse()
            if v6:GetAttribute("currentActiveDevice") == "computer" then
                l_bind_0.bind.Visible = false
                l_bind_0.dualBind.Visible = true
                l_bind_0.dualBind.firstBind.Image = "rbxassetid://" .. v9.requestAsset("bindIcons", "space")
                l_bind_0.dualBind.firstBind.Position = UDim2.new(0, 0, 0, 0)
                v35 = v1.Button1Down:Connect(function() --[[ Line: 375 ]]
                    -- upvalues: v48 (ref)
                    v48("attackTarget", Enum.UserInputState.Begin)
                end)
            elseif v6:GetAttribute("currentActiveDevice") == "xbox" then
                l_bind_0.bind.Image = "rbxassetid://" .. v9.requestAsset("bindIcons", "ButtonRT")
            elseif v6:GetAttribute("currentActiveDevice") == "playstation" then
                l_bind_0.bind.Image = "rbxassetid://" .. v9.requestAsset("bindIcons", "ButtonR2")
            end
        else
            v11.activateShiftLock()
        end
		
        l_LinearVelocity_0.Name = "liftBoost"
        l_LinearVelocity_0.VectorVelocity = Vector3.new(0, 0, 0, 0)
        l_LinearVelocity_0.Attachment0 = v4:FindFirstChildOfClass("Attachment")
        l_LinearVelocity_0.ForceLimitMode = Enum.ForceLimitMode.PerAxis
        l_LinearVelocity_0.MaxAxesForce = Vector3.new(0, 10000, 0, 0)
        l_LinearVelocity_0.Parent = v4
        if v52 == true then
            l_LinearVelocity_0.Enabled = false
            local v56 = nil
            local v57 = nil
            local v58 = nil
            do
                local l_v56_0, l_v57_0, l_v58_0 = v56, v57, v58
                l_v56_0 = v5:GetPropertyChangedSignal("FloorMaterial"):Connect(function() --[[ Line: 424 ]]
                    -- upvalues: v5 (ref), l_v56_0 (ref), v4 (ref), v8 (ref), l_LinearVelocity_0 (copy)
                    if v5.FloorMaterial ~= Enum.Material.Air then
                        l_v56_0:Disconnect()
                        l_v56_0 = nil
                        v4.Velocity = Vector3.new(0, 0, 0, 0)
                        v8.homingAttackStartUp:Play(0.2)
                        local l_v4_0 = v4
                        l_v4_0.CFrame = l_v4_0.CFrame + Vector3.new(0, 4, 0, 0)
                        l_LinearVelocity_0.Enabled = true
                    end
                end)
                l_v57_0 = l_LinearVelocity_0:GetPropertyChangedSignal("Name"):Connect(function() --[[ Line: 449 ]]
                    -- upvalues: l_v57_0 (ref), l_v58_0 (ref), l_v56_0 (ref)
                    l_v57_0:Disconnect()
                    l_v57_0 = nil
                    l_v58_0:Disconnect()
                    l_v58_0 = nil
                    if l_v56_0 ~= nil then
                        l_v56_0:Disconnect()
                        l_v56_0 = nil
                    end
                end)
                l_v58_0 = l_LinearVelocity_0.Destroying:Connect(function() --[[ Line: 471 ]]
                    -- upvalues: l_v58_0 (ref), l_v57_0 (ref), l_v56_0 (ref)
                    l_v58_0:Disconnect()
                    l_v58_0 = nil
                    l_v57_0:Disconnect()
                    l_v57_0 = nil
                    if l_v56_0 ~= nil then
                        l_v56_0:Disconnect()
                        l_v56_0 = nil
                    end
                end)
            end
        else
            v8.homingAttackStartUp:Play(0.2)
            local l_v4_1 = v4
            l_v4_1.CFrame = l_v4_1.CFrame + Vector3.new(0, 4, 0, 0)
        end
        v18:BindActionAtPriority("attackTarget", v48, false, 2002, Enum.KeyCode.Space, Enum.KeyCode.ButtonR2)
        v55 = l_LinearVelocity_0.Destroying:Connect(function() --[[ Line: 505 ]]
            -- upvalues: v55 (ref), v0 (ref)
            v55:Disconnect()
            v55 = nil
            v0.cancelHomingAttack()
        end)
    end
    v31 = v21:GetPropertyChangedSignal("Value"):Connect(function() --[[ Line: 518 ]]
        -- upvalues: v7 (copy), v0 (ref)
        if v7.homingAttack[1]:GetAttribute("active") == true then
            v0.cancelHomingAttack()
        end
    end)
    v38 = v20.ChildAdded:Connect(function(v64) --[[ Line: 529 ]]
        -- upvalues: v7 (copy), v0 (ref)
        if v64.Name == "homingAttackTimer" then
            local v65 = nil
            local v66 = nil
            v65 = v64:GetPropertyChangedSignal("Value"):Connect(function() --[[ Line: 539 ]]
                -- upvalues: v7 (ref), v64 (copy)
                if v7.homingAttack[1]:GetAttribute("active") == true then
                    v7.homingAttack[1].abilityText.Text = v64.Value
                end
            end)
            v7.homingAttack[1].abilityText.Text = v64.Value
            do
                local l_v65_0, l_v66_0 = v65, v66
                l_v66_0 = v64.Destroying:Connect(function() --[[ Line: 553 ]]
                    -- upvalues: v0 (ref), l_v66_0 (ref), l_v65_0 (ref)
                    v0.cancelHomingAttack()
                    l_v66_0:Disconnect()
                    l_v66_0 = nil
                    l_v65_0:Disconnect()
                    l_v65_0 = nil
                end)
            end
        end
    end)
    v32 = v8.homingAttack.Changed:Connect(function() --[[ Line: 572 ]]
        -- upvalues: v8 (copy), v17 (copy), v3 (copy), v33 (ref), v16 (copy), v4 (copy), v13 (copy), v22 (copy)
        if v8.homingAttack.IsPlaying then
            local v69 = v17:HasTag(v3, "team1") and "team1" or v17:HasTag(v3, "team2") and "team2" or nil
            v33 = v16.RenderStepped:Connect(function() --[[ Line: 581 ]]
                -- upvalues: v3 (ref), v17 (ref), v69 (copy), v33 (ref), v4 (ref), v13 (ref), v22 (ref)
                local l_workspace_PartsInPart_0 = workspace:GetPartsInPart(v3.torso.homingAttackHitbox)
                for _, v72 in pairs(l_workspace_PartsInPart_0) do
                    if v3:IsAncestorOf(v72) == false and v72.Parent.Parent then
                        local l_Parent_0 = v72.Parent.Parent
                        local v74 = v17:HasTag(l_Parent_0, "team1") and "team1" or v17:HasTag(l_Parent_0, "team2") and "team2" or nil
                        if v72.Name == "collision" and v17:HasTag(l_Parent_0, "exe") and (v69 ~= v74 or v69 == nil or v74 == nil) then
                            v33:Disconnect()
                            v33 = nil
                            if v4:FindFirstChild("liftBoostAttack") then
                                v4.liftBoostAttack:Destroy()
                            end
                            local l_LinearVelocity_1 = Instance.new("LinearVelocity")
                            l_LinearVelocity_1.Name = "revertHitBoost"
                            l_LinearVelocity_1.Attachment0 = v4:FindFirstChildOfClass("Attachment")
                            l_LinearVelocity_1.ForceLimitMode = Enum.ForceLimitMode.PerAxis
                            l_LinearVelocity_1.MaxAxesForce = Vector3.new(20000, 0, 20000, 0)
                            l_LinearVelocity_1.Parent = v4
                            l_LinearVelocity_1.VectorVelocity = -(v4.CFrame.LookVector * 75)
                            v13:AddItem(l_LinearVelocity_1, 0.3)
                            v22:FireServer("homingAttackTarget", l_Parent_0)
                        end
                    end
                end
            end)
            return
        else
            task.delay(0.5, function() --[[ Line: 644 ]]
                -- upvalues: v33 (ref)
                if v33 ~= nil then
                    v33:Disconnect()
                    v33 = nil
					-- Limpieza extra por seguridad
					if v34 then
						v34:Disconnect()
						v34 = nil
					end
                end
            end)
            return
        end
    end)
    v34 = v5.Died:Connect(function() --[[ Line: 658 ]]
        -- upvalues: v18 (copy)
        v18:UnbindAction("attackTarget")
        v18:UnbindAction("cancelHomingAttack")
    end)
end
return v0