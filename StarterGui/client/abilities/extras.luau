-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

--[[
    📖 DICCIONARIO MAESTRO: EXTRAS
    Este script maneja mecánicas adjuntas que no pertenecen a una habilidad principal, 
    sino al estado del jugador o del mapa (Minion Attack, Sangrado de Slash, etc.)

    VARIABLES (Argumentos pasados por Nivel 1):
    v1  : Character (Model)
    v2  : Humanoid
    v3  : Stats (PlayerGui.stats)
    v4  : DisplayPlayers (ReplicatedStorage)
    v5  : Nivel 1 Module (Ability Constructor - init.luau)
    v6  : DataStorage (Módulo de Datos / Animaciones)
    v7  : Animator Module (Para sacar animaciones de sangrado)
    v8  : Shortcuts Module (Para hitboxes y cooldowns)
    v9  : MobileButtons Module
    v10 : ContextActionService
    v11 : CollectionService
    v12 : TweenService
    v13 : AbilitiesScreen UI (Frame de habilidades)
    v14 : AbilityRemote (FireServer)
    v15 : Mouse
]]

local v0 = {}
v0.setExtras = function(v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15) --[[ Line: 3 ]] --[[ Name: setExtras ]]
    -- upvalues: v0 (copy)
    v0.setMinionAttackAbility = function() --[[ Line: 6 ]] --[[ Name: setMinionAttackAbility ]]
        -- upvalues: v11 (copy), v1 (copy), v4 (copy), v6 (copy), v8 (copy), v14 (copy), v0 (ref), v13 (copy), v5 (copy)
        local v16 = nil
        v16 = v11:GetInstanceAddedSignal("exe"):Connect(function(v17) --[[ Line: 12 ]]
            -- upvalues: v1 (ref), v16 (ref), v4 (ref), v6 (ref), v8 (ref), v11 (ref), v14 (ref), v0 (ref), v13 (ref), v5 (ref)
            if v17 == v1 then
                v16:Disconnect()
                v16 = nil
                local l_torso_0 = v1:WaitForChild("torso"):WaitForChild("torso")
                local l_arm1_0 = v1:WaitForChild("arm1")
                local l_hammer_0 = l_arm1_0:FindFirstChild("hammer")
                local v21 = l_hammer_0 and l_hammer_0:FindFirstChild("hammerMain")
                local v22 = v4:WaitForChild(v1.Name)
                local l_cooldowns_0 = v22:WaitForChild("cooldowns")
                local v24 = {
                    attack = v6.createAnimation(v6.requestAsset("abilityAnimations", "knucklesPunch")), 
                    hammerAttack = v6.createAnimation(v6.requestAsset("abilityAnimations", "amyHammerAttack"))
                }
                local v25 = {}
                local v26 = nil
                local v27 = {
                    mainHitbox = nil, 
                    secondaryHitbox = nil
                }
                v8.linkSwingToAnimation(v24.attack, l_torso_0.minionSwing)
                if v11:HasTag(v1, "amy") or v11:HasTag(v1, "amyrosefrontier") then
                    v8.linkSwingToAnimation(v24.hammerAttack, l_torso_0.swing)
                end
                local function v30(v28, v29) --[[ Line: 70 ]]
                    -- upvalues: v24 (copy), l_cooldowns_0 (copy), v14 (ref), l_hammer_0 (copy), v21 (copy), v8 (ref), l_arm1_0 (copy), v25 (copy), v27 (copy)
                    if v28 == "minionAttack" and v29 == Enum.UserInputState.Begin and not v24.attack.IsPlaying and l_cooldowns_0:FindFirstChild("knucklesPunchCooldown") == nil then
                        v14:FireServer("minionAttack")
                        if l_hammer_0 == nil or l_hammer_0 ~= nil and v21.Transparency ~= 0 then
                            v8.syncHitboxes(v24.attack, {
                                l_arm1_0.hitbox
                            }, v25, v27, false, 1.2)
                            return
                        elseif l_hammer_0 ~= nil and v21.Transparency == 0 then
                            v8.syncHitboxes(v24.hammerAttack, {
                                l_hammer_0.hammerHitbox
                            }, v25, v27, false, 1.1)
                        end
                    end
                end
                v0.cancelMinionAttack = function() --[[ Line: 95 ]]
                    -- upvalues: v14 (ref), v24 (copy)
                    v14:FireServer("cancelMinionAttack")
                    v24.attack:Stop(0.2)
                    v24.hammerAttack:Stop(0.2)
                end
                v13.regular:ClearAllChildren()
                v13.mobile:ClearAllChildren()
                local v31 = v5.createAbility("minionAttack", "F", "ButtonR2", "sonicExeAttack", true, v30, true)
                v8.setAbilityCooldowns(v22, l_cooldowns_0, {
                    v31
                }, {
                    {
                        "minionAttack", 
                        "knucklesPunchCooldown"
                    }
                }, script, v0.cancelMinionAttack)
                for _, v33 in pairs(v24) do
                    local v34 = nil
                    local v35 = nil
                    v34 = v33:GetMarkerReachedSignal("end"):Connect(function() --[[ Line: 126 ]]
                        -- upvalues: v31 (copy)
                        v31[1]:SetAttribute("active", false)
                    end)
                    v35 = v33.Stopped:Connect(function() --[[ Line: 132 ]]
                        -- upvalues: v11 (ref), v1 (ref), v0 (ref)
                        if v11:HasTag(v1, "canHit") then
                            v0.cancelMinionAttack()
                        end
                    end)
                end
                v26 = v11:GetInstanceAddedSignal("canHit"):Connect(function(v36) --[[ Line: 143 ]]
                    -- upvalues: v1 (ref), v31 (copy), v11 (ref)
                    if v36 == v1 then
                        v31[1]:SetAttribute("active", true)
                        local v37 = nil
                        do
                            local l_v37_0 = v37
                            l_v37_0 = v11:GetInstanceRemovedSignal("canHit"):Connect(function(v39) --[[ Line: 154 ]]
                                -- upvalues: v1 (ref), v31 (ref), l_v37_0 (ref)
                                if v39 == v1 then
                                    v31[1]:SetAttribute("active", false)
                                    l_v37_0:Disconnect()
                                    l_v37_0 = nil
                                end
                            end)
                        end
                    end
                end)
            end
        end)
    end
    v0.setSlashBleedout = function() --[[ Line: 174 ]] --[[ Name: setSlashBleedout ]]
        -- upvalues: v15 (copy), v7 (copy), v12 (copy), v14 (copy), v11 (copy), v1 (copy), v3 (copy), v6 (copy), v9 (copy), v10 (copy), v2 (copy)
        local function v66() --[[ Line: 177 ]] --[[ Name: setSlashMechanic ]]
            -- upvalues: v15 (ref), v7 (ref), v12 (ref), v14 (ref), v11 (ref), v1 (ref), v3 (ref), v6 (ref), v9 (ref), v10 (ref), v2 (ref)
            local l_bar_0 = v15.bar
            local l_bar_1 = l_bar_0.bar
            local l_mobileTip_0 = l_bar_0.mobileTip
            local l_charge_0 = l_bar_1.charge
            local l_bind_0 = l_bar_0.bind
			local _, v45 = pcall(function()
				return v7.requestBleedoutAnimation()
			end)
            local l_Size_0 = l_bind_0.Size
            local l_Position_0 = l_bind_0.Position
            local v48 = nil
            local v49 = TweenInfo.new(0.1, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
            local v50 = nil
            local v51 = TweenInfo.new(0.05, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
            local v52 = v12:Create(l_bind_0, v51, {
                Position = l_Position_0, 
                Size = l_Size_0
            })
            local v53 = 0
            local v54 = false
            local v55 = nil
            local v56 = nil
            local v57 = nil
            local v58 = nil
            local function v61(v59, v60) --[[ Line: 226 ]] --[[ Name: recoverBind ]]
                -- upvalues: v52 (copy), l_bind_0 (copy), v54 (ref), v53 (ref), v50 (ref), v12 (ref), l_charge_0 (copy), v49 (copy), l_bar_1 (copy), v14 (ref)
                if v59 == "recover" then
                    if v60 == Enum.UserInputState.Begin then
                        v52:Cancel()
                        l_bind_0.Position = UDim2.new(0.208, 0, -0.5, 0)
                        l_bind_0.Size = UDim2.new(0.574, 0, 1.914, 0)
                        if v54 == false and v53 < 15 then
                            v54 = true
                            v53 = v53 + 1
                            v50 = v12:Create(l_charge_0, v49, {
                                Position = UDim2.new(-(-(v53 / 15) + 1), 0, 0, 0)
                            })
                            v50:Play()
                            l_bar_1.charge:TweenPosition(UDim2.new(-(-(v53 / 15) + 1), 0, 0, 0), Enum.EasingDirection.Out, Enum.EasingStyle.Linear, 0.1)
							if v53 >= 15 then
                                v14:FireServer("slashRecover")
                            end
                            task.wait(0.05)
                            v54 = false
                            return
                        end
                    elseif v60 == Enum.UserInputState.End then
                        v52:Play()
                    end
                end
            end
            v57 = v11:GetInstanceAddedSignal("slashBleedout"):Connect(function(v62) --[[ Line: 282 ]]
                -- upvalues: v1 (ref), v45 (copy), l_bar_0 (copy), v3 (ref), l_bind_0 (copy), v6 (ref), l_mobileTip_0 (copy), v48 (ref), v9 (ref), v55 (ref), v56 (ref), v61 (copy), v10 (ref), v11 (ref), v53 (ref), v50 (ref), v12 (ref), l_charge_0 (copy), v49 (copy)
                if v62 == v1 then
					local v63 = nil
					pcall(function() v45:Play(0.2, nil, 0.75) end)
                    l_bar_0.Visible = true
                    v3:SetAttribute("canJump", false)
                    if v3:GetAttribute("currentActiveDevice") == "computer" then
                        l_bind_0.Visible = true
                        l_bind_0.Image = "rbxassetid://" .. v6.requestAsset("bindIcons", "space")
                    elseif v3:GetAttribute("currentActiveDevice") == "xbox" or v3:GetAttribute("currentActiveDevice") == "playstation" then
                        l_bind_0.Visible = true
                        if v3:GetAttribute("currentActiveDevice") == "xbox" then
                            l_bind_0.Image = "rbxassetid://" .. v6.requestAsset("bindIcons", "ButtonA")
                        elseif v3:GetAttribute("currentActiveDevice") == "playstation" then
                            l_bind_0.Image = "rbxassetid://" .. v6.requestAsset("bindIcons", "ButtonCross")
                        end
                    else
                        l_bind_0.Visible = false
                        l_mobileTip_0.Text = "TAP THE JUMP BUTTON!"
                        l_mobileTip_0.Visible = true
                        v48 = v9.getJumpButton()
                        if v48 ~= nil then
                            v48.Visible = true
                            v48.icon.ImageColor3 = Color3.fromRGB(0, 255, 0)
                            v55 = v48:GetPropertyChangedSignal("Visible"):Connect(function() --[[ Line: 341 ]]
                                -- upvalues: v48 (ref)
                                if v48.Visible == false then
                                    v48.Visible = true
                                end
                            end)
                            v56 = v48.MouseButton1Click:Connect(function() --[[ Line: 352 ]]
                                -- upvalues: v61 (ref)
                                v61("recover", Enum.UserInputState.Begin)
                            end)
                        end
                    end
                    v10:BindActionAtPriority("recover", v61, false, 2005, Enum.KeyCode.Space, Enum.KeyCode.ButtonA)
                    do
                        local l_v63_0 = v63
                        l_v63_0 = v11:GetInstanceRemovedSignal("slashBleedout"):Connect(function(v65) --[[ Line: 363 ]]
                            -- upvalues: v1 (ref), l_v63_0 (ref), v55 (ref), v56 (ref), v53 (ref), v48 (ref), l_bar_0 (ref), l_bind_0 (ref), l_mobileTip_0 (ref), v50 (ref), v12 (ref), l_charge_0 (ref), v49 (ref), v10 (ref), v3 (ref), v45 (ref)
                            if v65 == v1 then
                                l_v63_0:Disconnect()
                                l_v63_0 = nil
                                if v55 ~= nil then
                                    v55:Disconnect()
                                    v55 = nil
                                end
                                if v56 ~= nil then
                                    v56:Disconnect()
                                    v56 = nil
                                end
                                v53 = 0
                                if v48 ~= nil then
                                    v48.icon.ImageColor3 = Color3.fromRGB(255, 255, 255)
                                end
                                l_bar_0.Visible = false
                                l_bind_0.Visible = false
                                l_mobileTip_0.Visible = false
                                v50 = v12:Create(l_charge_0, v49, {
                                    Position = UDim2.new(-(-(v53 / 15) + 1), 0, 0, 0)
                                })
                                v50:Play()
                                v10:UnbindAction("recover")
                                task.delay(0.3, function() --[[ Line: 413 ]]
                                    -- upvalues: v3 (ref)
                                    v3:SetAttribute("canJump", true)
								end)
								pcall(function() v45:Stop(0.2) end)
                            end
                        end)
                    end
                end
            end)
            v58 = v2.Died:Connect(function() --[[ Line: 427 ]]
                -- upvalues: v10 (ref)
                v10:UnbindAction("recover")
            end)
        end
        if v11:HasTag(v1, "in-game") then
            v66()
            return
        else
            local v67 = nil
            v67 = v11:GetInstanceAddedSignal("in-game"):Connect(function(v68) --[[ Line: 449 ]]
                -- upvalues: v1 (ref), v67 (ref), v66 (copy)
                if v68 == v1 then
                    v67:Disconnect()
                    v67 = nil
                    v66()
                end
            end)
            return
        end
    end
    v0.checkForFrameVisibility = function() --[[ Line: 469 ]] --[[ Name: checkForFrameVisibility ]]
        -- upvalues: v3 (copy), v13 (copy)
        local v69 = nil
        local v70 = nil
        if v3:GetAttribute("isDowned") == false and v3:GetAttribute("isDead") == false then
            v13.Visible = true
        end
        v69 = v3:GetAttributeChangedSignal("isDowned"):Connect(function() --[[ Line: 483 ]]
            -- upvalues: v3 (ref), v13 (ref)
            if v3:GetAttribute("isDowned") == true then
                v13.Visible = false
                return
            else
                if v3:GetAttribute("isDead") == false then
                    v13.Visible = true
                end
                return
            end
        end)
        v70 = v3:GetAttributeChangedSignal("isDead"):Connect(function() --[[ Line: 498 ]]
            -- upvalues: v3 (ref), v13 (ref)
            if v3:GetAttribute("isDead") == true then
                v13.Visible = false
                return
            else
                if v3:GetAttribute("isDowned") == false then
                    v13.Visible = true
                end
                return
            end
        end)
    end
end
return v0