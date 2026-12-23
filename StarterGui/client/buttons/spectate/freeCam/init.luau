-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local v0 = {}
v0.setFreecam = function(v1) --[[ Line: 3 ]] --[[ Name: setFreecam ]]
	-- upvalues: v0 (copy)
	local _ = Enum.ContextActionPriority.Low.Value
	local l_Value_1 = Enum.ContextActionPriority.High.Value
	local _ = game:GetService("ContextActionService")
	local v5 = Vector2.new(0.75, 1) * 8
	local _ = UserSettings():GetService("UserGameSettings")
	local l_UserInputService_0 = game:GetService("UserInputService")
	local l_RunService_0 = game:GetService("RunService")
	local l_LocalPlayer_0 = game.Players.LocalPlayer
	local l_PlayerScripts_0 = l_LocalPlayer_0.PlayerScripts
	local _ = l_LocalPlayer_0.PlayerGui
	local l_CurrentCamera_0 = workspace.CurrentCamera
	local l_ContextActionModule_0 = require(script:WaitForChild("ContextActionModule"))
	local l_PlayerModule_0 = require(l_PlayerScripts_0:WaitForChild("PlayerModule"))
	local l_PlayerInput_0 = l_ContextActionModule_0.PlayerInput
	local l_l_PlayerModule_0_Controls_0 = l_PlayerModule_0:GetControls()
	local v17 = {}
	v17.__index = v17
	v17.new = function(v18, v19) --[[ Line: 51 ]] --[[ Name: new ]]
		-- upvalues: v17 (copy)
		local v20 = setmetatable({}, v17)
		v20.F = v18
		v20.P = v19
		v20.V = v19 * 0
		return v20
	end
	v17.Update = function(v21, v22, v23) --[[ Line: 59 ]] --[[ Name: Update ]]
		local v24 = v21.F * 2 * 3.141592653589793
		local l_P_0 = v21.P
		local l_V_0 = v21.V
		local v27 = v23 - l_P_0
		local v28 = math.exp(-v24 * v22)
		local v29 = v23 + (l_V_0 * v22 - v27 * (v24 * v22 + 1)) * v28
		local v30 = (v24 * v22 * (v27 * v24 - l_V_0) + l_V_0) * v28
		v21.P = v29
		v21.V = v30
		return v29
	end
	v17.Reset = function(v31, v32) --[[ Line: 76 ]] --[[ Name: Reset ]]
		v31.Position = v32
		v31.Velocity = v32 * 0
	end
	local v33 = Vector3.new(0, 0, 0, 0)
	local l_zero_0 = Vector2.zero
	local v35 = 0
	local v36 = v17.new(5, (Vector3.new(0, 0, 0, 0)))
	local v37 = v17.new(4, Vector2.zero)
	local v38 = v17.new(5, 0)
	local v39 = {}
	local function v45(v40) --[[ Line: 98 ]] --[[ Name: ThumbstickCurve ]]
		local function _(v41) --[[ Line: 104 ]] --[[ Name: FCurve ]]
			return (math.exp(v41 * 2) - 1) / 6.38905609893065
		end
		local function _(v43) --[[ Line: 109 ]] --[[ Name: FDeadzone ]]
			return (math.exp((v43 - 0.15) / 0.85 * 2) - 1) / 6.38905609893065
		end
		return math.sign(v40) * math.clamp((math.exp((math.abs(v40) - 0.15) / 0.85 * 2) - 1) / 6.38905609893065, 0, 1)
	end
	local function v49(v46) --[[ Line: 117 ]] --[[ Name: AdjustTouchPitchSensitivity ]]
		-- upvalues: l_CurrentCamera_0 (copy)
		if workspace.CurrentCamera == l_CurrentCamera_0 then
			local v47 = l_CurrentCamera_0.CFrame:ToEulerAnglesYXZ()
			if v46.Y * v47 >= 0 then
				return v46
			else
				local _ = (1 - (math.abs(v47) * 2 / 3.141592653589793) ^ 0.75) * 0.75 + 0.25
			end
		end
		return v46
	end
	local function v56(v50) --[[ Line: 136 ]] --[[ Name: IsInDynamicThumbstickArea ]]
		-- upvalues: l_l_PlayerModule_0_Controls_0 (copy)
		local l_touchGui_0 = l_l_PlayerModule_0_Controls_0.touchGui
		if l_touchGui_0 and l_touchGui_0.Enabled then
			local l_touchControlFrame_0 = l_l_PlayerModule_0_Controls_0.touchControlFrame
			if l_touchControlFrame_0 then
				local l_DynamicThumbstickFrame_0 = l_touchControlFrame_0:FindFirstChild("DynamicThumbstickFrame")
				if l_DynamicThumbstickFrame_0 then
					local l_AbsolutePosition_0 = l_DynamicThumbstickFrame_0.AbsolutePosition
					local v55 = l_AbsolutePosition_0 + l_DynamicThumbstickFrame_0.AbsoluteSize
					if v50.X >= l_AbsolutePosition_0.X and v50.Y >= l_AbsolutePosition_0.Y and v50.X <= v55.X and v50.Y <= v55.Y then
						return true
					end
				end
			end
		end
		return false
	end
	local v57 = {
		ButtonX = 0, 
		ButtonY = 0, 
		DPadDown = 0, 
		DPadUp = 0, 
		ButtonL2 = 0, 
		ButtonR2 = 0, 
		Thumbstick1 = Vector2.zero, 
		Thumbstick2 = Vector2.zero
	}
	local v58 = {
		W = 0, 
		A = 0, 
		S = 0, 
		D = 0, 
		E = 0, 
		Q = 0, 
		U = 0, 
		H = 0, 
		J = 0, 
		K = 0, 
		I = 0, 
		Y = 0, 
		Up = 0, 
		Down = 0, 
		LeftShift = 0, 
		RightShift = 0
	}
	local v59 = {
		Delta = Vector2.zero, 
		MouseWheel = 0
	}
	local v60 = {
		Move = Vector2.zero, 
		Pinch = 0
	}
	local v61 = Vector2.one * 0.04908738521234052
	local v62 = Vector2.one * 0.19634954084936207
	local v63 = Vector2.one * 0.39269908169872414
	local v64 = {}
	local v65 = nil
	local v66 = nil
	local v67 = {}
	local v68 = false
	local v69 = 1
	local l_v58_0 = v58 --[[ copy: 28 -> 47 ]]
	local l_v45_0 = v45 --[[ copy: 24 -> 48 ]]
	local l_v57_0 = v57 --[[ copy: 27 -> 49 ]]
	do
		local l_v64_0, l_v65_0, l_v66_0, l_v68_0, l_v69_0 = v64, v65, v66, v68, v69
		v39.Vel = function(v78) --[[ Line: 218 ]] --[[ Name: Vel ]]
			-- upvalues: l_l_PlayerModule_0_Controls_0 (copy), l_v69_0 (ref), l_v58_0 (copy), l_v45_0 (copy), l_v57_0 (copy), l_PlayerInput_0 (copy), l_v68_0 (ref)
			local l_l_l_PlayerModule_0_Controls_0_MoveVector_0 = l_l_PlayerModule_0_Controls_0:GetMoveVector()
			l_v69_0 = math.clamp(l_v69_0 + v78 * (l_v58_0.Up - l_v58_0.Down) * 0.75, 0.01, 4)
			local v80 = Vector3.new(l_v45_0(l_v57_0.Thumbstick1.X), l_v45_0(l_v57_0.ButtonR2) - l_v45_0(l_v57_0.ButtonL2), (l_v45_0(-l_v57_0.Thumbstick1.Y))) * Vector3.new(1, 1, 1, 0)
			local v81 = Vector3.new(l_v58_0.D - l_v58_0.A + l_v58_0.K - l_v58_0.H, l_v58_0.E - l_v58_0.Q + l_v58_0.I - l_v58_0.Y, l_v58_0.S - l_v58_0.W + l_v58_0.J - l_v58_0.U) * Vector3.new(1, 1, 1, 0)
			return (if l_PlayerInput_0.CurrentInput == l_PlayerInput_0.InputTypes.TOUCH then Vector3.new(l_v45_0(l_l_l_PlayerModule_0_Controls_0_MoveVector_0.X), l_v45_0(l_l_l_PlayerModule_0_Controls_0_MoveVector_0.Y), (l_v45_0(l_l_l_PlayerModule_0_Controls_0_MoveVector_0.Z))) * Vector3.new(1, 1, 1, 0) else v80 + v81) * (l_v69_0 * (l_v68_0 and 0.25 or 1))
		end
		local l_v59_0 = v59 --[[ copy: 29 -> 50 ]]
		local l_v61_0 = v61 --[[ copy: 31 -> 51 ]]
		local l_v60_0 = v60 --[[ copy: 30 -> 52 ]]
		v39.Pan = function(_) --[[ Line: 250 ]] --[[ Name: Pan ]]
			-- upvalues: l_v45_0 (copy), l_v57_0 (copy), v63 (copy), l_v59_0 (copy), l_v61_0 (copy), l_v60_0 (copy), v62 (copy)
			local v86 = Vector2.new(l_v45_0(l_v57_0.Thumbstick2.Y), (l_v45_0(-l_v57_0.Thumbstick2.X))) * v63
			local v87 = l_v59_0.Delta * l_v61_0
			local v88 = l_v60_0.Move * v62
			l_v59_0.Delta = Vector2.zero
			l_v60_0.Move = Vector2.zero
			return v86 + v87 + v88
		end
		v39.Fov = function(_) --[[ Line: 262 ]] --[[ Name: Fov ]]
			-- upvalues: l_v57_0 (copy), l_v59_0 (copy), l_v60_0 (copy)
			local v90 = (l_v57_0.ButtonX - l_v57_0.ButtonY) * 0.25
			local v91 = l_v59_0.MouseWheel * 1
			local v92 = l_v60_0.Pinch * 0.01
			l_v59_0.MouseWheel = 0
			l_v60_0.Pinch = 0
			return v90 + v91 + v92
		end
		local function v96(_, v94, v95) --[[ Line: 271 ]] --[[ Name: Keypress ]]
			-- upvalues: l_v58_0 (copy)
			l_v58_0[v95.KeyCode.Name] = v94 == Enum.UserInputState.Begin and 1 or 0
			return Enum.ContextActionResult.Sink
		end
		local function v100(_, v98, v99) --[[ Line: 276 ]] --[[ Name: GpButton ]]
			-- upvalues: l_v57_0 (copy)
			l_v57_0[v99.KeyCode.Name] = v98 == Enum.UserInputState.Begin and 1 or 0
			return Enum.ContextActionResult.Sink
		end
		local function v105(_, _, v103) --[[ Line: 281 ]] --[[ Name: MousePan ]]
			-- upvalues: l_v59_0 (copy)
			local l_Delta_0 = v103.Delta
			l_v59_0.Delta = Vector2.new(-l_Delta_0.Y, -l_Delta_0.X)
			return Enum.ContextActionResult.Sink
		end
		local function v109(_, _, v108) --[[ Line: 287 ]] --[[ Name: Thumb ]]
			-- upvalues: l_v57_0 (copy)
			l_v57_0[v108.KeyCode.Name] = v108.Position
			return Enum.ContextActionResult.Sink
		end
		local function v113(_, _, v112) --[[ Line: 292 ]] --[[ Name: Trigger ]]
			-- upvalues: l_v57_0 (copy)
			l_v57_0[v112.KeyCode.Name] = v112.Position.Z
			return Enum.ContextActionResult.Sink
		end
		local function v117(_, _, v116) --[[ Line: 297 ]] --[[ Name: MouseWheel ]]
			-- upvalues: l_v59_0 (copy)
			l_v59_0[v116.UserInputType.Name] = -v116.Position.Z
			return Enum.ContextActionResult.Sink
		end
		local function _(v118) --[[ Line: 302 ]] --[[ Name: Zero ]]
			for v119, v120 in pairs(v118) do
				v118[v119] = v120 * 0
			end
		end
		local l_v56_0 = v56 --[[ copy: 26 -> 53 ]]
		v39.StartCapture = function() --[[ Line: 308 ]] --[[ Name: StartCapture ]]
			-- upvalues: l_ContextActionModule_0 (copy), v96 (copy), l_Value_1 (copy), v105 (copy), v117 (copy), v100 (copy), v113 (copy), v109 (copy), v67 (copy), l_UserInputService_0 (copy), l_v59_0 (copy), l_v65_0 (ref), l_v56_0 (copy), l_v64_0 (ref), l_v60_0 (copy), l_CurrentCamera_0 (copy), l_v66_0 (ref), l_v68_0 (ref)
			l_ContextActionModule_0:BindActionAtPriority("FreecamKeyboard", v96, false, l_Value_1, Enum.KeyCode.W, Enum.KeyCode.U, Enum.KeyCode.A, Enum.KeyCode.H, Enum.KeyCode.S, Enum.KeyCode.J, Enum.KeyCode.D, Enum.KeyCode.K, Enum.KeyCode.E, Enum.KeyCode.I, Enum.KeyCode.Q, Enum.KeyCode.Y, Enum.KeyCode.Up, Enum.KeyCode.Down)
			l_ContextActionModule_0:BindActionAtPriority("FreecamMousePan", v105, false, l_Value_1, Enum.UserInputType.MouseMovement)
			l_ContextActionModule_0:BindActionAtPriority("FreecamMouseWheel", v117, false, l_Value_1, Enum.UserInputType.MouseWheel)
			l_ContextActionModule_0:BindActionAtPriority("FreecamGamepadButton", v100, false, l_Value_1, Enum.KeyCode.ButtonX, Enum.KeyCode.ButtonY)
			l_ContextActionModule_0:BindActionAtPriority("FreecamGamepadTrigger", v113, false, l_Value_1, Enum.KeyCode.ButtonR2, Enum.KeyCode.ButtonL2)
			l_ContextActionModule_0:BindActionAtPriority("FreecamGamepadThumbstick", v109, false, l_Value_1, Enum.KeyCode.Thumbstick1, Enum.KeyCode.Thumbstick2)
			table.insert(v67, l_UserInputService_0.PointerAction:Connect(function(v123, v124, v125, v126) --[[ Line: 324 ]]
				-- upvalues: l_v59_0 (ref)
				if not v126 then
					l_v59_0.Delta = Vector2.new(-v124.Y, -v124.X)
					l_v59_0.MouseWheel = -v123 + -v125
				end
			end))
			table.insert(v67, l_UserInputService_0.InputBegan:Connect(function(v127, v128) --[[ Line: 331 ]]
				-- upvalues: l_v65_0 (ref), l_v56_0 (ref), l_v64_0 (ref), l_UserInputService_0 (ref)
				if v127.UserInputType == Enum.UserInputType.Touch then
					if not l_v65_0 and l_v56_0(v127.Position) and not v128 then
						l_v65_0 = v127
						return
					else
						l_v64_0[v127] = v128
						return
					end
				else
					if v127.UserInputType == Enum.UserInputType.MouseButton2 then
						l_UserInputService_0.MouseBehavior = Enum.MouseBehavior.LockCurrentPosition
					end
					return
				end
			end))
			table.insert(v67, l_UserInputService_0.InputChanged:Connect(function(v129, v130) --[[ Line: 343 ]]
				-- upvalues: l_v65_0 (ref), l_v64_0 (ref), l_v60_0 (ref), l_CurrentCamera_0 (ref), l_v66_0 (ref)
				local v131 = false
				if v129.UserInputType == Enum.UserInputType.Touch and v129.UserInputState == Enum.UserInputState.Change and v129 ~= l_v65_0 then
					if type(l_v64_0[v129]) ~= "boolean" then
						l_v64_0[v129] = v130
					end
					local v132 = {}
					for v133, v134 in pairs(l_v64_0) do
						if not v134 then
							table.insert(v132, v133)
						end
					end
					if #v132 == 1 and l_v64_0[v129] == false then
						local l_Delta_1 = v129.Delta
						local l_l_v60_0_0 = l_v60_0
						local l_Move_0 = l_l_v60_0_0.Move
						local v138 = Vector2.new(-l_Delta_1.Y, -l_Delta_1.X)
						local v139
						if workspace.CurrentCamera == l_CurrentCamera_0 then
							local v140 = l_CurrentCamera_0.CFrame:ToEulerAnglesYXZ()
							if v138.Y * v140 >= 0 then
								v139 = v138
								v131 = true
							else
								local _ = (1 - (math.abs(v140) * 2 / 3.141592653589793) ^ 0.75) * 0.75 + 0.25
							end
						end
						if not v131 then
							v139 = v138
						end
						v131 = false
						l_l_v60_0_0.Move = l_Move_0 + v139
					end
					if #v132 == 2 then
						local l_Magnitude_0 = (v132[1].Position - v132[2].Position).Magnitude
						if l_v66_0 then
							local l_l_v60_0_1 = l_v60_0
							l_l_v60_0_1.Pinch = l_l_v60_0_1.Pinch + -(l_Magnitude_0 - l_v66_0)
						end
						l_v66_0 = l_Magnitude_0
						return
					else
						l_v66_0 = nil
					end
				end
			end))
			table.insert(v67, l_UserInputService_0.InputEnded:Connect(function(v144, _) --[[ Line: 377 ]]
				-- upvalues: l_v65_0 (ref), l_v64_0 (ref), l_v66_0 (ref), l_UserInputService_0 (ref)
				if v144.UserInputType == Enum.UserInputType.Touch then
					if v144 == l_v65_0 then
						l_v65_0 = nil
					end
					if l_v64_0[v144] == false then
						l_v66_0 = nil
					end
					l_v64_0[v144] = nil
					return
				else
					if v144.UserInputType == Enum.UserInputType.MouseButton2 then
						l_UserInputService_0.MouseBehavior = Enum.MouseBehavior.Default
					end
					return
				end
			end))
			l_ContextActionModule_0:BindActionAtPriority("FreecamShiftSpeed", function(_, v147, _) --[[ Line: 393 ]]
				-- upvalues: l_v68_0 (ref)
				if v147 == Enum.UserInputState.Begin then
					l_v68_0 = true
					return
				else
					if v147 == Enum.UserInputState.End or v147 == Enum.UserInputState.Cancel then
						l_v68_0 = false
					end
					return
				end
			end, false, l_Value_1, Enum.KeyCode.LeftShift, Enum.KeyCode.RightShift, Enum.KeyCode.ButtonR1)
		end
		v39.StopCapture = function() --[[ Line: 402 ]] --[[ Name: StopCapture ]]
			-- upvalues: l_v69_0 (ref), l_v57_0 (copy), l_v58_0 (copy), l_v59_0 (copy), l_ContextActionModule_0 (copy), l_v64_0 (ref), l_v65_0 (ref), l_v66_0 (ref), v67 (copy)
			l_v69_0 = 1
			local l_l_v57_0_0 = l_v57_0
			for v150, v151 in pairs(l_l_v57_0_0) do
				l_l_v57_0_0[v150] = v151 * 0
			end
			l_l_v57_0_0 = l_v58_0
			for v152, v153 in pairs(l_l_v57_0_0) do
				l_l_v57_0_0[v152] = v153 * 0
			end
			l_l_v57_0_0 = l_v59_0
			for v154, v155 in pairs(l_l_v57_0_0) do
				l_l_v57_0_0[v154] = v155 * 0
			end
			l_ContextActionModule_0:UnbindAction("FreecamKeyboard")
			l_ContextActionModule_0:UnbindAction("FreecamMousePan")
			l_ContextActionModule_0:UnbindAction("FreecamMouseWheel")
			l_ContextActionModule_0:UnbindAction("FreecamGamepadButton")
			l_ContextActionModule_0:UnbindAction("FreecamGamepadTrigger")
			l_ContextActionModule_0:UnbindAction("FreecamGamepadThumbstick")
			l_ContextActionModule_0:UnbindAction("FreecamShiftSpeed")
			l_v64_0 = {}
			l_v65_0 = nil
			l_v66_0 = nil
			for _, v157 in ipairs(v67) do
				if v157.Connected then
					v157:Disconnect()
				end
			end
			table.clear(v67)
		end
	end
	function v45(v158) --[[ Line: 426 ]] --[[ Name: StepFreecam ]]
		-- upvalues: v36 (copy), v39 (copy), v37 (copy), v38 (copy), v35 (ref), l_zero_0 (ref), v5 (copy), v33 (ref), l_CurrentCamera_0 (copy)
		local v159 = v36:Update(v158, v39.Vel(v158))
		local v160 = v37:Update(v158, v39.Pan(v158))
		local v161 = v38:Update(v158, v39.Fov(v158))
		local v162 = math.sqrt(0.7002075382097097 / math.tan((math.rad(v35 / 2))))
		v35 = math.clamp(v35 + v161 * 300 * (v158 / v162), 1, 120)
		l_zero_0 = l_zero_0 + v160 * v5 * (v158 / v162)
		l_zero_0 = Vector2.new(math.clamp(l_zero_0.X, -1.5707963267948966, 1.5707963267948966), l_zero_0.Y % 6.283185307179586)
		local v163 = CFrame.new(v33) * CFrame.fromOrientation(l_zero_0.X, l_zero_0.Y, 0) * CFrame.new(v159 * Vector3.new(64, 64, 64, 0) * v158)
		v33 = v163.Position
		l_CurrentCamera_0.CFrame = v163
		l_CurrentCamera_0.FieldOfView = v35
	end
	v49 = {}
	v56 = nil
	v57 = nil
	v58 = nil
	v59 = nil
	v60 = nil
	v61 = false
	do
		local l_v56_1, l_v57_1, l_v58_1, l_v59_1, l_v60_1, l_v61_1 = v56, v57, v58, v59, v60, v61
		v49.Push = function() --[[ Line: 466 ]] --[[ Name: Push ]]
			-- upvalues: l_v61_1 (ref), l_v60_1 (ref), l_CurrentCamera_0 (copy), l_v56_1 (ref), l_UserInputService_0 (copy), l_v58_1 (ref), l_v59_1 (ref), l_v57_1 (ref)
			if not l_v61_1 then
				l_v61_1 = true
				l_v60_1 = l_CurrentCamera_0.FieldOfView
				l_CurrentCamera_0.FieldOfView = 70
				l_v56_1 = l_UserInputService_0.MouseBehavior
				l_UserInputService_0.MouseBehavior = Enum.MouseBehavior.Default
				l_v58_1 = l_CurrentCamera_0.CameraType
				l_CurrentCamera_0.CameraType = Enum.CameraType.Scriptable
				l_v59_1 = l_CurrentCamera_0.CFrame
				l_v57_1 = l_UserInputService_0.MouseIconEnabled
			end
		end
		v49.Pop = function() --[[ Line: 491 ]] --[[ Name: Pop ]]
			-- upvalues: l_v61_1 (ref), l_UserInputService_0 (copy), l_v56_1 (ref), l_CurrentCamera_0 (copy), l_v60_1 (ref), v1 (copy), l_v58_1 (ref), l_v59_1 (ref), l_v57_1 (ref)
			if l_v61_1 then
				l_v61_1 = false
				l_UserInputService_0.MouseBehavior = l_v56_1
				l_CurrentCamera_0.FieldOfView = l_v60_1
				if v1.Value == false then
					l_CurrentCamera_0.CameraType = l_v58_1
					l_CurrentCamera_0.CFrame = l_v59_1
				end
				l_v58_1 = nil
				l_v59_1 = nil
				l_v60_1 = nil
				l_v57_1 = nil
				l_v56_1 = nil
			end
		end
	end
	v0.startFreecam = function() --[[ Line: 528 ]] --[[ Name: startFreecam ]]
		-- upvalues: l_CurrentCamera_0 (copy), l_zero_0 (ref), v33 (ref), v35 (ref), v36 (copy), v37 (copy), v38 (copy), v49 (copy), l_RunService_0 (copy), v45 (copy), v39 (copy)
		local l_CFrame_0 = l_CurrentCamera_0.CFrame
		l_zero_0 = Vector2.new(l_CFrame_0:ToEulerAnglesYXZ())
		v33 = l_CFrame_0.Position
		v35 = l_CurrentCamera_0.FieldOfView
		v36:Reset((Vector3.new(0, 0, 0, 0)))
		v37:Reset(Vector2.zero)
		v38:Reset(0)
		v49.Push()
		l_RunService_0:BindToRenderStep("Freecam", Enum.RenderPriority.Camera.Value + 1, v45)
		v39.StartCapture()
	end
	v0.stopFreecam = function() --[[ Line: 552 ]] --[[ Name: stopFreecam ]]
		-- upvalues: v39 (copy), l_RunService_0 (copy), v49 (copy)
		v39.StopCapture()
		l_RunService_0:UnbindFromRenderStep("Freecam")
		v49.Pop()
	end
end
return v0