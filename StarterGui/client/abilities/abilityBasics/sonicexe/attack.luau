-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local v0 = {}

-- Variables
local localPlayer = game.Players.LocalPlayer
local replicatedStorage = game:GetService("ReplicatedStorage")
local displayPlayers = replicatedStorage:WaitForChild("displayPlayers")

v0.setAttack = function(v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15) --[[ Line: 3 ]] --[[ Name: setAttack ]]
    -- upvalues: v0 (copy)
	v13.linkSwingToAnimation(v11.attack, v1.swing)
	local displayFolder = displayPlayers:FindFirstChild(localPlayer.Name)
    local v16 = false
    local v17 = 0
    local v18 = false
    local v19 = false
    local v20 = {}
    local v21 = nil
    local v22 = nil
    local v23 = nil
    local v24 = nil
    local l_abilityName_0 = v10.attack[1].abilityName
    l_abilityName_0.Text = l_abilityName_0.Text .. " (HOLD)"
    l_abilityName_0 = v10.attack[2].abilityName
    l_abilityName_0.Text = l_abilityName_0.Text .. " (HOLD)"
    function l_abilityName_0() --[[ Line: 38 ]]
        -- upvalues: v4 (copy)
        if v4:FindFirstChild("lunge") then
            v4.lunge:Destroy()
            return
        else
            if v4:FindFirstChild("lungeSlowdown") then
                v4.lungeSlowdown:Destroy()
            end
            return
        end
    end
    v23 = v4.ChildAdded:Connect(function(v26) --[[ Line: 53 ]]
        -- upvalues: v4 (copy), v11 (copy)
        if v26.Name == "knockback" then
            if v4:FindFirstChild("lunge") then
                v4.lunge:Destroy()
            elseif v4:FindFirstChild("lungeSlowdown") then
                v4.lungeSlowdown:Destroy()
            end
            v11.attack:Stop(0.1)
        end
    end)
    v24 = v5:GetInstanceAddedSignal("stunned"):Connect(function(v27) --[[ Line: 66 ]]
        -- upvalues: v2 (copy), v4 (copy), v11 (copy)
        if v27 == v2 then
            if v4:FindFirstChild("lunge") then
                v4.lunge:Destroy()
            elseif v4:FindFirstChild("lungeSlowdown") then
                v4.lungeSlowdown:Destroy()
            end
            v11.attack:Stop(0.1)
        end
    end)
    v0.attack = function(v28) --[[ Line: 79 ]] --[[ Name: attack ]]
        -- upvalues: v13 (copy), v8 (copy), v19 (ref), v11 (copy), v5 (copy), v2 (copy), v4 (copy), v10 (copy), v9 (copy), v17 (ref), v18 (ref), v14 (copy), v20 (copy), v7 (copy), v0 (ref), v22 (ref), v21 (ref), v6 (copy), v16 (ref), v15 (copy), v12 (copy), v3 (copy)
		if v28 == Enum.UserInputState.Begin and v13.checkForCooldowns(v8, "sonicExeAttackCooldown") == false and not displayFolder:FindFirstChild("grappled") then
            if v19 == false and not v11.attack.IsPlaying and not v5:HasTag(v2, "canHit") and v4:FindFirstChild("knockback") == nil and v10.invisibility[1]:GetAttribute("active") == false and v10.spindash[1]:GetAttribute("active") == false then
                if v4:FindFirstChild("lunge") then
                    v4.lunge:Destroy()
                elseif v4:FindFirstChild("lungeSlowdown") then
                    v4.lungeSlowdown:Destroy()
                end
                v13.secureLocalCooldowns(v8, "sonicExeAttackCooldown")
                v9:FireServer("attack")
                v17 = 0
                v18 = false
                v10.attack[1]:SetAttribute("active", true)
                v14.stopJumpingAnimation()
                v14.stopAllLandingAnimations()
                v19 = true
                table.clear(v20)
                v11.attack:Play(0.1, nil, 2)
                v7:SetAttribute("canJump", false)
                local v29 = nil
                local v30 = nil
                local v31 = nil
                local v32 = nil
                v29 = v11.attack.Stopped:Connect(function() --[[ Line: 138 ]]
                    -- upvalues: v7 (ref), v0 (ref), v10 (ref), v19 (ref), v13 (ref), v29 (ref), v30 (ref), v31 (ref), v22 (ref), v32 (ref)
                    v7:SetAttribute("canJump", true)
                    v0.cancelAttack()
                    v10.attack[1]:SetAttribute("active", false)
                    v19 = false
                    v13.disconnectStuff({
                        v29, 
                        v30, 
                        v31, 
                        v22, 
                        v32
                    })
                end)
                v30 = v11.attack:GetMarkerReachedSignal("end"):Connect(function() --[[ Line: 157 ]]
                    -- upvalues: v4 (ref), v18 (ref)
                    task.delay(0.05, function() --[[ Line: 160 ]]
                        -- upvalues: v4 (ref), v18 (ref)
                        if v4:FindFirstChild("lunge") then
                            v4.lunge.Name = "lungeSlowdown"
                        end
                        v18 = true
                    end)
                end)
                v31 = v10.attack[1]:GetAttributeChangedSignal("enabled"):Connect(function() --[[ Line: 174 ]]
                    -- upvalues: v10 (ref), v11 (ref)
                    if v10.attack[1]:GetAttribute("enabled") == false then
                        v11.attack:Stop(0.1)
                    end
                end)
                v22 = v11.attack:GetMarkerReachedSignal("charged"):Connect(function() --[[ Line: 184 ]]
                    -- upvalues: v11 (ref), v21 (ref), v6 (ref), v16 (ref), v19 (ref), v17 (ref), v0 (ref), v13 (ref)
                    v11.attack:AdjustSpeed(0)
                    v21 = v6.Stepped:Connect(function() --[[ Line: 190 ]]
                        -- upvalues: v16 (ref), v19 (ref), v17 (ref), v0 (ref), v13 (ref), v21 (ref)
                        if v16 == false and v19 == true then
                            v16 = true
                            if v17 < 5 then
                                v17 = v17 + 1
                            else
                                v0.attack(Enum.UserInputState.End)
                            end
                            task.wait(0.1)
                            v16 = false
                            return
                        else
                            if v19 == false then
                                v13.disconnectStuff({
                                    v21
                                })
                            end
                            return
                        end
                    end)
                end)
                v32 = v5:GetInstanceRemovedSignal("canHit"):Connect(function(v33) --[[ Line: 223 ]]
                    -- upvalues: v2 (ref), v10 (ref)
                    if v33 == v2 then
                        v10.attack[1]:SetAttribute("active", false)
                    end
                end)
                return
            end
        elseif v28 == Enum.UserInputState.End and v19 == true then
            v14.stopJumpingAnimation()
            v14.stopAllLandingAnimations()
            v19 = false
            v13.disconnectStuff({
                v22, 
                v21
            })
            v13.syncHitboxes(v11.attack, {
                v15.arm1.hitbox, 
                v15.arm2.hitbox
            }, v20, v12, true)
            v11.attack:AdjustSpeed(1)
            if not v5:HasTag(v2, "stunned") and v4:FindFirstChild("knocked") == nil and v17 >= 0.2 then
                local v34 = nil
                local v35 = false
                local v36 = 19
                local l_LinearVelocity_0 = Instance.new("LinearVelocity")
                l_LinearVelocity_0.Name = "lunge"
                l_LinearVelocity_0.Attachment0 = v4:FindFirstChildOfClass("Attachment")
                l_LinearVelocity_0.ForceLimitMode = Enum.ForceLimitMode.PerAxis
                l_LinearVelocity_0.MaxAxesForce = Vector3.new(20000, 0, 20000, 0)
                l_LinearVelocity_0.Parent = v4
                do
                    local l_v34_0, l_v35_0, l_v36_0 = v34, v35, v36
                    l_v34_0 = v6.Stepped:Connect(function() --[[ Line: 284 ]]
                        -- upvalues: v18 (ref), l_v35_0 (ref), l_v36_0 (ref), v7 (ref), l_LinearVelocity_0 (copy), v3 (ref), v5 (ref), v2 (ref)
                        if v18 == true then
                            if l_v35_0 == false then
                                l_v35_0 = true
                                if l_v36_0 < 45 then
                                    l_v36_0 = l_v36_0 + 1
                                end
                                task.wait(0.02)
                                l_v35_0 = false
                            end
                            if v7:GetAttribute("isRunning") == true then
                                l_LinearVelocity_0.VectorVelocity = v3.MoveDirection * l_v36_0
                                if v5:HasTag(v2, "shot") then
                                    local l_l_LinearVelocity_0_0 = l_LinearVelocity_0
                                    l_l_LinearVelocity_0_0.VectorVelocity = l_l_LinearVelocity_0_0.VectorVelocity * 0.75
                                    return
                                end
                            else
                                l_LinearVelocity_0.VectorVelocity = v3.MoveDirection * 15
                                return
                            end
                        elseif v3.MoveDirection ~= Vector3.new(0, 0, 0, 0) and v7:GetAttribute("isRunning") == true and v3.FloorMaterial ~= Enum.Material.Air then
                            if v5:HasTag(v2, "shot") then
                                l_LinearVelocity_0.VectorVelocity = v3.MoveDirection * 56
                                return
                            else
                                l_LinearVelocity_0.VectorVelocity = v3.MoveDirection * 63
                                return
                            end
                        elseif v3.MoveDirection ~= Vector3.new(0, 0, 0, 0) and v7:GetAttribute("isRunning") == true and v3.FloorMaterial == Enum.Material.Air then
                            l_LinearVelocity_0.VectorVelocity = v3.MoveDirection * 40
                            return
                        else
                            l_LinearVelocity_0.VectorVelocity = v3.MoveDirection * 15
                        end
                    end)
                    if v3.MoveDirection ~= Vector3.new(0, 0, 0, 0) and v7:GetAttribute("isRunning") == true then
                        if v5:HasTag(v2, "shot") then
                            l_LinearVelocity_0.VectorVelocity = v3.MoveDirection * 56
                        else
                            l_LinearVelocity_0.VectorVelocity = v3.MoveDirection * 63
                        end
                    end
                    task.delay(3, function() --[[ Line: 363 ]]
                        -- upvalues: l_LinearVelocity_0 (copy), v13 (ref), l_v34_0 (ref)
                        if l_LinearVelocity_0 ~= nil then
                            l_LinearVelocity_0:Destroy()
                        end
                        v13.disconnectStuff({
                            l_v34_0
                        })
                    end)
                end
            end
            table.clear(v20)
        end
    end
    v0.cancelAttack = function() --[[ Line: 382 ]] --[[ Name: cancelAttack ]]
        -- upvalues: v9 (copy), v11 (copy)
        v9:FireServer("cancelAttack")
        v11.attack:Stop(0.1)
    end
end
return v0