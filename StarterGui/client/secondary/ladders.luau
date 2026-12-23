-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

return {
    setLadders = function(v0, v1, v2, v3, v4) --[[ Line: 3 ]] --[[ Name: setLadders ]]
        local v5 = nil
        local function v17(v6, v7, v8) --[[ Line: 9 ]] --[[ Name: checkForLadders ]]
            for _, v10 in pairs(v6:GetChildren()) do
                if v10.ClassName == "Model" then
                    local v11 = nil
                    for _, v13 in pairs(v10:GetChildren()) do
                        v13.Transparency = v7
                        v13.CanCollide = v8
                    end
                    do
                        local l_v11_0 = v11
                        l_v11_0 = v10.ChildAdded:Connect(function(v15) --[[ Line: 30 ]]
                            -- upvalues: v7 (copy), v8 (copy), l_v11_0 (ref)
                            v15.Transparency = v7
                            v15.CanCollide = v8
                            local v16 = nil
                            v16 = v15:GetPropertyChangedSignal("Transparency"):Connect(function() --[[ Line: 41 ]]
                                -- upvalues: v16 (ref), l_v11_0 (ref)
                                v16:Disconnect()
                                v16 = nil
                                if l_v11_0 ~= nil then
                                    l_v11_0:Disconnect()
                                    l_v11_0 = nil
                                end
                            end)
                        end)
                    end
                end
            end
        end
        local function v21(v18) --[[ Line: 65 ]] --[[ Name: enableLadders ]]
            -- upvalues: v3 (copy), v1 (copy), v17 (copy)
            local l_Folder_0 = v3:FindFirstChildOfClass("Folder")
            if l_Folder_0 ~= nil then
                local l_ladders_0 = l_Folder_0:WaitForChild("default"):WaitForChild("ladders")
                if v18 == true then
                    v1:SetStateEnabled(Enum.HumanoidStateType.Climbing, true)
                    v17(l_ladders_0, 0, true)
                    return
                else
                    v1:SetStateEnabled(Enum.HumanoidStateType.Climbing, false)
                    v17(l_ladders_0, 1, false)
                end
            end
        end
        local function v40(v22) --[[ Line: 99 ]] --[[ Name: exeTag ]]
            -- upvalues: v21 (copy), v4 (copy), v0 (copy), v2 (copy)
            local v23 = false
            local v24 = nil
            local function v38() --[[ Line: 108 ]] --[[ Name: basicTagChecks ]]
                -- upvalues: v23 (ref), v21 (ref), v4 (ref), v0 (ref), v2 (ref), v22 (copy)
                if v23 == false then
                    v23 = true
                    v21(true)
                    local v25 = v4:WaitForChild(v0.Name)
                    local v26 = nil
                    local v27 = nil
                    local v28 = nil
                    v27 = v25.ChildAdded:Connect(function(v29) --[[ Line: 129 ]]
                        -- upvalues: v21 (ref), v2 (ref), v0 (ref), v22 (ref)
                        if v29.Name == "grabbing" then
                            v21(false)
                            local v30 = nil
                            do
                                local l_v30_0 = v30
                                l_v30_0 = v29.Destroying:Connect(function() --[[ Line: 140 ]]
                                    -- upvalues: l_v30_0 (ref), v2 (ref), v0 (ref), v22 (ref), v21 (ref)
                                    l_v30_0:Disconnect()
                                    l_v30_0 = nil
                                    if v2:HasTag(v0, v22) and not v2:HasTag(v0, "stunned") then
                                        v21(true)
                                    end
                                end)
                            end
                        end
                    end)
                    v26 = v2:GetInstanceAddedSignal("stunned"):Connect(function(v32) --[[ Line: 161 ]]
                        -- upvalues: v0 (ref), v21 (ref), v2 (ref), v22 (ref), v25 (copy)
                        if v32 == v0 then
                            v21(false)
                            local v33 = nil
                            do
                                local l_v33_0 = v33
                                l_v33_0 = v2:GetInstanceRemovedSignal("stunned"):Connect(function(v35) --[[ Line: 172 ]]
                                    -- upvalues: v0 (ref), l_v33_0 (ref), v2 (ref), v22 (ref), v25 (ref), v21 (ref)
                                    if v35 == v0 then
                                        l_v33_0:Disconnect()
                                        l_v33_0 = nil
                                        if v2:HasTag(v0, v22) and v25:FindFirstChild("grabbing") == nil then
                                            v21(true)
                                        end
                                    end
                                end)
                            end
                        end
                    end)
                    do
                        local l_v28_0 = v28
                        l_v28_0 = v2:GetInstanceRemovedSignal(v22):Connect(function(v37) --[[ Line: 196 ]]
                            -- upvalues: v0 (ref), v21 (ref), l_v28_0 (ref)
                            if v37 == v0 then
                                v21(false)
                                l_v28_0:Disconnect()
                                l_v28_0 = nil
                            end
                        end)
                    end
                end
            end
            if v2:HasTag(v0, v22) then
                v38()
            else
                v24 = v2:GetInstanceAddedSignal(v22):Connect(function(v39) --[[ Line: 224 ]]
                    -- upvalues: v0 (ref), v38 (copy)
                    if v39 == v0 then
                        v38()
                    end
                end)
            end
        end
        v21(false)
        v5 = v3.ChildAdded:Connect(function(v41) --[[ Line: 242 ]]
            -- upvalues: v21 (copy)
            if v41.ClassName == "Folder" then
                v21(false)
            end
        end)
        v40("sonicexe")
        v40("kolossos")
		v40("knuckles")
		v40("rouge")
    end
}