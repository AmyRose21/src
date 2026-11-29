local v0 = {}
v0.setSelfDestruct = function(_, v2, _, v4, v5)
	local v6 = nil
	v2.selfDestruct[1].Visible = false
	v0.selfDestruct = function(v7)
		if v7 == Enum.UserInputState.Begin then
			v0.callSelfDestruct()
		end
	end
	v0.callSelfDestruct = function()
		if v4.Value == 0 then
			v5:FireServer("selfDestruct")
			task.wait(0.1)
			if game.Players.LocalPlayer.Character:HasTag("selfDestructing") then
				v2.selfDestruct[1]:SetAttribute("charging", true)
				v2.selfDestruct[1].charging.text.Text = 3
				local v8 = 3
				v2.selfDestruct[1].charging.text.Text = v8
				for i = v8, 1, -1 do
					v2.selfDestruct[1].charging.text.Text = i
					task.wait(1)
				end
				v2.selfDestruct[1].charging.text.Text = 0
				task.wait(0.1)
				v2.selfDestruct[1]:SetAttribute("charging", false)
				return
			end
			return
		else
			return
		end
	end
	v0.cancelSelfDestruct = function()
	end
	v6 = v4:GetPropertyChangedSignal("Value"):Connect(function()
		if v4.Value <= 0 then
			v2.selfDestruct[1].Visible = true
		end
	end)
end
return v0