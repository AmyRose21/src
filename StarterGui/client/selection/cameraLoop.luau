-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local v0 = {}

v0.setCameraLoop = function(v1, v2, v3, v4, v5, _, _, _) --[[ Line: 3 ]] --[[ Name: setCameraLoop ]]
	-- upvalues: v0 (copy)
	local _ = TweenInfo.new(15, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
	local v10 = nil
	local _ = v5:FindFirstChildOfClass("Folder"):WaitForChild("default"):WaitForChild("cameras"):WaitForChild("selection")
	local v12 = nil
	local v13 = nil
	local v14 = nil
	
	v12 = v3:GetPropertyChangedSignal("Visible"):Connect(function() --[[ Line: 37 ]]
		-- upvalues: v3 (copy), v12 (ref), v14 (ref), v10 (ref), v1 (copy), v2 (copy), v13 (ref)
		if v3.Visible == false then
			v12:Disconnect()
			v12 = nil
			if v14 ~= nil then
				v14:Disconnect()
				v14 = nil
			end
			if v10 ~= nil then
				v10:Cancel()
				v10 = nil
			end
			v1.CameraType = Enum.CameraType.Custom
			v1.CameraSubject = v2
			v13:Disconnect()
			v13 = nil
		end
	end)
	
	v13 = v2.Died:Connect(function() --[[ Line: 75 ]]
		-- upvalues: v10 (ref), v14 (ref), v1 (copy), v2 (copy)
		if v10 ~= nil then
			v10:Cancel()
			v10 = nil
		end
		if v14 ~= nil then
			v14:Disconnect()
			v14 = nil
		end
		v1.CameraType = Enum.CameraType.Custom
		v1.CameraSubject = v2
	end)
	
	v0.setSelectionCamera = function(v15)
		if v15 then
			v1.CameraType = Enum.CameraType.Scriptable
	
			local foundCframe = v4:WaitForChild(v15, 1)
			if foundCframe then
				v1.CFrame = foundCframe.CFrame
			else
				warn("Camera target '" .. v15 .. "' not found in time, picking a random camera")
				v1.CFrame = game.Workspace.game.selectionIntro["camera" .. math.random(1, 2)].CFrame
			end
		end
	end
end

return v0