-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local v0 = {}
v0.setAnimationUpdater = function(v1, v2, v3, v4, v5, v6, v7, v8) --[[ Line: 3 ]] --[[ Name: setAnimationUpdater ]]
    -- upvalues: v0 (copy)
    local v9 = {
        v6.walk, 
        v6.injuredWalk, 
        v6.invisibleWalk, 
        v6.run, 
        v6.injuredRun, 
        v6.invisibleRun, 
        v6.sprint
    }
    local v10 = {
        v6.walk, 
        v6.injuredWalk, 
        v6.invisibleWalk, 
        v6.run, 
        v6.injuredRun, 
        v6.invisibleRun, 
        v6.sprint, 
        v6.fall
    }
    local v11 = nil
    local v12 = nil
	local function v17(v13, v14, v15, v16) --[[ Line: 49 ]] --[[ Name: syncAnimation ]]
		-- upvalues: v1 (copy), v2 (copy)
		if v15 == nil or v15 == 0 then 
			warn("[syncAnimation] called with invalid v15 value:", v15)
			return 
		end
		local speedFactor = v2:GetAttribute("currentSpeed")
		if typeof(speedFactor) ~= "number" then
			warn("[syncAnimation]: currentSpeed attribute is not a number:", speedFactor)
			speedFactor = 1 
		end
		local calculatedSpeed = v14 .. v2:GetAttribute("currentSpeed") / v15
		if not v13.IsPlaying then
			v1.stopAnimations(v16, 0.2)
			v13:Play(0.2, nil, calculatedSpeed) 
		else
			v13:AdjustSpeed(calculatedSpeed) 
		end
	end
    v0.playIdle = function() --[[ Line: 68 ]] --[[ Name: playIdle ]]
        -- upvalues: v3 (copy), v4 (copy), v1 (copy), v6 (copy)
        if v3:HasTag(v4, "invisible") then
            v1.stopAnimations({
                v6.idle, 
                v6.injuredIdle
            }, 0.2)
            if not v6.invisibleIdle.IsPlaying then
                v6.invisibleIdle:Play(0.2)
                return
            end
        elseif v3:HasTag(v4, "injured") then
            v1.stopAnimations({
                v6.idle, 
                v6.invisibleIdle
            }, 0.2)
            if not v6.injuredIdle.IsPlaying then
                v6.injuredIdle:Play(0.2)
                return
            end
        else
            v1.stopAnimations({
                v6.invisibleIdle, 
                v6.invisibleIdle
            }, 0.2)
            if not v6.idle.IsPlaying then
                v6.idle:Play(0.2)
            end
        end
    end
    v0.updateAnimations = function(v18, v19, v20, v21) --[[ Line: 105 ]] --[[ Name: updateAnimations ]]
        -- upvalues: v6 (copy), v5 (copy), v1 (copy), v9 (copy), v2 (copy), v3 (copy), v4 (copy), v17 (copy), v10 (copy), v0 (ref)
        

        if not v6.climb.IsPlaying then
            if v5.FloorMaterial == Enum.Material.Air then
                if not v6.fall.IsPlaying then
                    v6.fall:Play(0.2, nil, 1)
                end
                v1.stopAnimations(v9, 0.2)
            elseif v5.FloorMaterial ~= Enum.Material.Air then
                v6.fall:Stop(0.2)
            end
            if v5.WalkSpeed > 0 and v5.MoveDirection ~= Vector3.new(0, 0, 0, 0) then
                if v2:GetAttribute("isDowned") == false and v2:GetAttribute("isDead") == false then
                    if v5.FloorMaterial ~= Enum.Material.Air then
                        if v5.WalkSpeed >= 40 and v3:HasTag(v4, "alive") then
                            v17(v6.sprint, v18, v21, v10)
                            return
                        elseif v2:GetAttribute("isRunning") == false or v2:GetAttribute("canRun") == false then
                            if v3:HasTag(v4, "invisible") then
                                v17(v6.invisibleWalk, v18, v19, v10)
                                return
                            elseif v3:HasTag(v4, "injured") then
                                v17(v6.injuredWalk, v18, v19, v10)
                                return
                            else
                                v17(v6.walk, v18, v19, v10)
                                return
                            end
                        elseif v2:GetAttribute("isRunning") == true and v2:GetAttribute("canRun") == true then
                            if v3:HasTag(v4, "invisible") then
                                v17(v6.invisibleRun, v18, v20, v10)
                                return
                            elseif v3:HasTag(v4, "injured") then
                                v17(v6.injuredRun, v18, v20, v10)
                                return
                            else
                                v17(v6.run, v18, v20, v10)
                                return
                            end
                        end
                    end
                elseif v2:GetAttribute("isDowned") == true or v2:GetAttribute("isDead") == true then
                    v1.stopAnimations(v9, 0.2)
                    return
                end
            elseif v5.MoveDirection == Vector3.new(0, 0, 0, 0) or v5.WalkSpeed <= 0 then
                v1.stopAnimations(v9, 0.2)
                v0.playIdle()
                return
            end
        elseif v5:GetState() ~= Enum.HumanoidStateType.Climbing and v6.climb.IsPlaying then
            v1.stopAnimations({
                v6.climb
            }, 0.2)
            if v3:HasTag(v4, "invisible") then
                v6.invisibleIdle:Play(0.2)
                return
            else
                v6.idle:Play(0.2)
            end
        end
    end
    v11 = v3:GetInstanceAddedSignal("injured"):Connect(function(v22) --[[ Line: 217 ]]
        -- upvalues: v4 (copy), v0 (ref), v7 (copy), v8 (copy), v3 (copy)
        if v22 == v4 then
            v0.playIdle()
            v0.updateAnimations("", v7, v8)
            local v23 = nil
            do
                local l_v23_0 = v23
                l_v23_0 = v3:GetInstanceRemovedSignal("injured"):Connect(function(v25) --[[ Line: 231 ]]
                    -- upvalues: v4 (ref), v0 (ref), v7 (ref), v8 (ref), l_v23_0 (ref)
                    if v25 == v4 then
                        v0.updateAnimations("", v7, v8)
                        v0.playIdle()
                        l_v23_0:Disconnect()
                        l_v23_0 = nil
                    end
                end)
            end
        end
    end)
    v12 = v3:GetInstanceAddedSignal("invisible"):Connect(function(v26) --[[ Line: 251 ]]
        -- upvalues: v4 (copy), v0 (ref), v7 (copy), v8 (copy), v3 (copy)
        if v26 == v4 then
            v0.playIdle()
            v0.updateAnimations("", v7, v8)
            local v27 = nil
            do
                local l_v27_0 = v27
                l_v27_0 = v3:GetInstanceRemovedSignal("invisible"):Connect(function(v29) --[[ Line: 265 ]]
                    -- upvalues: v4 (ref), v0 (ref), v7 (ref), v8 (ref), l_v27_0 (ref)
                    if v29 == v4 then
                        v0.updateAnimations("", v7, v8)
                        v0.playIdle()
                        l_v27_0:Disconnect()
                        l_v27_0 = nil
                    end
                end)
            end
        end
    end)
end
return v0