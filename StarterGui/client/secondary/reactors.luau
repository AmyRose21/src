-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

return {
    setMapReactors = function(v0, v1, v2) --[[ Line: 3 ]] --[[ Name: setMapReactors ]]
        local v3 = nil
        local function v17(v4) --[[ Line: 9 ]]
            -- upvalues: v0 (copy), v1 (copy)
            local l_reactors_0 = v4 and v4:WaitForChild("reactors")
			local v6 = nil
			if l_reactors_0 then
				v6 = l_reactors_0.ChildAdded:Connect(function(v7) --[[ Line: 18 ]]
					-- upvalues: v0 (ref), v1 (ref)
					local v8 = nil
					local v9 = false
					v8 = v7.Touched:Connect(function(v10) --[[ Line: 29 ]]
						-- upvalues: v9 (ref), v0 (ref), v1 (ref), v7 (copy)
						if v9 == false and v10:IsDescendantOf(v0) == true and v1:GetAttribute("reactorZone") ~= v7.Name then
							v9 = true
							v1:SetAttribute("reactorZone", v7.Name)
							task.wait(0.25)
							v9 = false
						end
					end)
				end)
				for _, v12 in pairs(l_reactors_0:GetChildren()) do
					local v13 = nil
					local v14 = false
					do
						local l_v14_0 = v14
						v13 = v12.Touched:Connect(function(v16) --[[ Line: 63 ]]
							-- upvalues: l_v14_0 (ref), v0 (ref), v1 (ref), v12 (copy)
							if l_v14_0 == false and v16:IsDescendantOf(v0) == true and v1:GetAttribute("reactorZone") ~= v12.Name then
								l_v14_0 = true
								v1:SetAttribute("reactorZone", v12.Name)
								task.wait(0.25)
								l_v14_0 = false
							end
						end)
					end
				end
			end
        end
        v3 = v2.ChildAdded:Connect(function(v18) --[[ Line: 87 ]]
            -- upvalues: v17 (copy)
            if v18.ClassName == "Folder" then
                v17(v18)
            end
        end)
        if v2:FindFirstChildOfClass("Folder") ~= nil then
            v17(v2:FindFirstChildOfClass("Folder"))
        end
    end
}