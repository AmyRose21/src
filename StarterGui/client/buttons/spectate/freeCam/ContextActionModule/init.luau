-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local l_ContextActionService_0 = game:GetService("ContextActionService")
local _ = game:GetService("ReplicatedStorage")
local l_UserInputService_0 = game:GetService("UserInputService")
local l_ContentProvider_0 = game:GetService("ContentProvider")
local _ = game:GetService("RunService")
local l_GuiService_0 = game:GetService("GuiService")
local l_Players_0 = game:GetService("Players")
local l_PlayerGui_0 = game.Players.LocalPlayer.PlayerGui
l_ContentProvider_0:PreloadAsync({
	"rbxassetid://97166756", 
	"rbxassetid://97166444"
})
local v8 = {}
local v9 = {}
local v10 = {
	PlayerInput = require(script:WaitForChild("PlayerInput"))
}
local v11 = {}
local function v12(v13) --[[ Line: 27 ]] --[[ Name: DeepCopy ]]
	-- upvalues: v12 (copy)
	local v14 = {}
	for v15, v16 in pairs(v13) do
		if type(v16) == "table" then
			v16 = v12(v16)
		end
		v14[v15] = v16
	end
	return v14
end
local function _(v17, v18) --[[ Line: 38 ]] --[[ Name: ConvertUDim2ToVector2 ]]
	return Vector2.new(v17.X * v18.X.Scale + v18.X.Offset, v17.Y * v18.Y.Scale + v18.Y.Offset)
end
v10.GetAbsoluteSizeAndPositionOfJumpButton = function(_) --[[ Line: 45 ]] --[[ Name: GetAbsoluteSizeAndPositionOfJumpButton ]]
	if workspace.CurrentCamera then
		local l_ViewportSize_0 = workspace.CurrentCamera.ViewportSize
		local v22 = math.min(l_ViewportSize_0.X, l_ViewportSize_0.Y) <= 500
		local v23 = v22 and 70 or 120
		local v24 = UDim2.fromOffset(v23, v23)
		local v25 = Vector2.new(l_ViewportSize_0.X * v24.X.Scale + v24.X.Offset, l_ViewportSize_0.Y * v24.Y.Scale + v24.Y.Offset)
		local v26 = if v22 then UDim2.new(1, -(v23 * 1.5 - 10), 1, -v23 - 20) else UDim2.new(1, -(v23 * 1.5 - 10), 1, -v23 * 1.75)
		v24 = Vector2.new(l_ViewportSize_0.X * v26.X.Scale + v26.X.Offset, l_ViewportSize_0.Y * v26.Y.Scale + v26.Y.Offset)
		return v25.X, v25.Y, v24.X, v24.Y
	else
		return 0, 0, 0, 0
	end
end
local function _(v27) --[[ Line: 63 ]] --[[ Name: LoadFlag ]]
	local l_status_0, l_result_0 = pcall(function() --[[ Line: 64 ]]
		-- upvalues: v27 (copy)
		return UserSettings():IsUserFeatureEnabled(v27)
	end)
	return l_status_0 and l_result_0
end
if not l_Players_0.LocalPlayer then
	l_Players_0:GetPropertyChangedSignal("LocalPlayer"):Wait()
	local _ = l_Players_0.LocalPlayer
end
local l_v10_AbsoluteSizeAndPositionOfJumpButton_0, v33, v34, v35 = v10:GetAbsoluteSizeAndPositionOfJumpButton()
local l_pcall_0 = pcall
local v37 = "UserHideControlsWhenMenuOpen"
local l_v37_0 = v37 --[[ copy: 23 -> 41 ]]
local v39
l_pcall_0, v39 = l_pcall_0(function() --[[ Line: 64 ]]
	-- upvalues: l_v37_0 (copy)
	return UserSettings():IsUserFeatureEnabled(l_v37_0)
end)
local v40 = l_pcall_0 and v39
l_pcall_0 = Enum.UserInputType.None
v39 = v10.PlayerInput
v37 = l_UserInputService_0.TouchEnabled
local l_ScreenGui_0 = Instance.new("ScreenGui")
l_ScreenGui_0.Name = "ButtonScreenGui"
l_ScreenGui_0.ZIndexBehavior = Enum.ZIndexBehavior.Global
l_ScreenGui_0.IgnoreGuiInset = true
l_ScreenGui_0.ResetOnSpawn = false
l_ScreenGui_0.DisplayOrder = 1
l_ScreenGui_0.Archivable = false
l_ScreenGui_0.Parent = if v37 then l_PlayerGui_0 else nil
local function v42() --[[ Line: 92 ]] --[[ Name: OnTouchControlsEnabledChanged ]]
	-- upvalues: l_ScreenGui_0 (copy), l_GuiService_0 (copy)
	l_ScreenGui_0.Enabled = l_GuiService_0.TouchControlsEnabled
end
l_ScreenGui_0.Enabled = l_GuiService_0.TouchControlsEnabled
l_GuiService_0:GetPropertyChangedSignal("TouchControlsEnabled"):Connect(v42)
local l_Frame_0 = Instance.new("Frame")
l_Frame_0.Name = "ButtonFrame"
l_Frame_0.Size = UDim2.fromScale(1, 1)
l_Frame_0.BackgroundTransparency = 1
l_Frame_0.BorderSizePixel = 0
l_Frame_0.ZIndex = 1
l_Frame_0.Active = false
l_Frame_0.Archivable = false
l_Frame_0.Parent = l_ScreenGui_0
if v40 then
	l_Frame_0.Visible = not l_GuiService_0.MenuIsOpen
	l_GuiService_0.MenuOpened:Connect(function() --[[ Line: 109 ]]
		-- upvalues: l_Frame_0 (copy)
		l_Frame_0.Visible = false
	end)
	l_GuiService_0.MenuClosed:Connect(function() --[[ Line: 112 ]]
		-- upvalues: l_Frame_0 (copy)
		l_Frame_0.Visible = true
	end)
end
local function v48(_) --[[ Line: 117 ]] --[[ Name: OnInputTypeChanged ]]
	-- upvalues: l_UserInputService_0 (copy), l_pcall_0 (ref), v9 (copy)
	local l_l_UserInputService_0_LastInputType_0 = l_UserInputService_0:GetLastInputType()
	if l_l_UserInputService_0_LastInputType_0 ~= l_pcall_0 then
		l_pcall_0 = l_l_UserInputService_0_LastInputType_0
		for _, v47 in pairs(v9) do
			if v47.Button then
				v47.Button.Visible = l_pcall_0 == Enum.UserInputType.Touch
			end
		end
	end
end
if v39.CurrentInput then
	v48(v39.CurrentInput)
end
v39.InputTypeChanged.Event:Connect(v48)
local function v60(v49) --[[ Line: 133 ]] --[[ Name: CreateNewButton ]]
	-- upvalues: v39 (copy), l_v10_AbsoluteSizeAndPositionOfJumpButton_0 (copy), v33 (copy), v34 (copy), v35 (copy)
	local l_ImageButton_0 = Instance.new("ImageButton")
	l_ImageButton_0.Name = v49 .. "Button"
	l_ImageButton_0.BackgroundTransparency = 1
	l_ImageButton_0.BorderSizePixel = 0
	l_ImageButton_0.AutoButtonColor = false
	l_ImageButton_0.Image = "rbxassetid://97166444"
	l_ImageButton_0.AnchorPoint = Vector2.new(0.5, 1)
	l_ImageButton_0.Active = true
	l_ImageButton_0.ZIndex = 2
	l_ImageButton_0.Visible = v39.CurrentInput == v39.InputTypes.TOUCH
	l_ImageButton_0.SizeConstraint = Enum.SizeConstraint.RelativeYY
	l_ImageButton_0.Archivable = false
	l_ImageButton_0:SetAttribute("Size", UDim2.fromOffset(l_v10_AbsoluteSizeAndPositionOfJumpButton_0 * 0.8, v33 * 0.8))
	l_ImageButton_0:SetAttribute("Position", UDim2.new(0.5, 0, 0, -20))
	local l_UISizeConstraint_0 = Instance.new("UISizeConstraint")
	l_UISizeConstraint_0.MinSize = Vector2.new(35, 35)
	l_UISizeConstraint_0.MaxSize = Vector2.new(85, 85)
	l_UISizeConstraint_0.Archivable = false
	l_UISizeConstraint_0.Parent = l_ImageButton_0
	local l_UICorner_0 = Instance.new("UICorner")
	l_UICorner_0.CornerRadius = UDim.new(1, 0)
	l_UICorner_0.Archivable = false
	l_UICorner_0.Parent = l_ImageButton_0
	local l_ImageLabel_0 = Instance.new("ImageLabel")
	l_ImageLabel_0.Name = "ActionIcon"
	l_ImageLabel_0.BackgroundTransparency = 1
	l_ImageLabel_0.BorderSizePixel = 0
	l_ImageLabel_0.Image = ""
	l_ImageLabel_0.Size = UDim2.fromScale(0.65, 0.65)
	l_ImageLabel_0.AnchorPoint = Vector2.new(0.5, 0.5)
	l_ImageLabel_0.Position = UDim2.fromScale(0.5, 0.5)
	l_ImageLabel_0.Active = false
	l_ImageLabel_0.ZIndex = 5
	l_ImageLabel_0.Archivable = false
	l_ImageLabel_0.Parent = l_ImageButton_0
	local l_TextLabel_0 = Instance.new("TextLabel")
	l_TextLabel_0.Name = "ActionTitle"
	l_TextLabel_0.FontFace = Font.fromEnum(Enum.Font.SourceSansBold)
	l_TextLabel_0.TextColor3 = Color3.fromRGB(255, 255, 255)
	l_TextLabel_0.BackgroundTransparency = 1
	l_TextLabel_0.BorderSizePixel = 0
	l_TextLabel_0.Text = ""
	l_TextLabel_0.Size = UDim2.fromScale(1, 1)
	l_TextLabel_0.TextWrapped = true
	l_TextLabel_0.TextScaled = true
	l_TextLabel_0.Active = false
	l_TextLabel_0.ZIndex = 6
	l_TextLabel_0.Archivable = false
	l_TextLabel_0.Parent = l_ImageButton_0
	local l_UIStroke_0 = Instance.new("UIStroke")
	l_UIStroke_0.LineJoinMode = Enum.LineJoinMode.Miter
	l_UIStroke_0.Archivable = false
	l_UIStroke_0.Parent = l_TextLabel_0
	local l_UITextSizeConstraint_0 = Instance.new("UITextSizeConstraint")
	l_UITextSizeConstraint_0.MinTextSize = 9
	l_UITextSizeConstraint_0.MaxTextSize = 18
	l_UITextSizeConstraint_0.Archivable = false
	l_UITextSizeConstraint_0.Parent = l_TextLabel_0
	local function v59() --[[ Line: 199 ]] --[[ Name: UpdateContextButtonSizeAndPosition ]]
		-- upvalues: l_ImageButton_0 (copy), l_v10_AbsoluteSizeAndPositionOfJumpButton_0 (ref), v33 (ref), v34 (ref), v35 (ref)
		local l_l_ImageButton_0_Attribute_0 = l_ImageButton_0:GetAttribute("Size")
		local l_l_ImageButton_0_Attribute_1 = l_ImageButton_0:GetAttribute("Position")
		l_ImageButton_0.Size = UDim2.fromOffset(l_v10_AbsoluteSizeAndPositionOfJumpButton_0 * l_l_ImageButton_0_Attribute_0.X.Scale + l_l_ImageButton_0_Attribute_0.X.Offset, v33 * l_l_ImageButton_0_Attribute_0.Y.Scale + l_l_ImageButton_0_Attribute_0.Y.Offset)
		l_ImageButton_0.Position = UDim2.fromOffset(v34 + l_v10_AbsoluteSizeAndPositionOfJumpButton_0 * l_l_ImageButton_0_Attribute_1.X.Scale + l_l_ImageButton_0_Attribute_1.X.Offset, v35 + v33 * l_l_ImageButton_0_Attribute_1.Y.Scale + l_l_ImageButton_0_Attribute_1.Y.Offset)
	end
	v59()
	l_ImageButton_0:GetAttributeChangedSignal("Size"):Connect(v59)
	l_ImageButton_0:GetAttributeChangedSignal("Position"):Connect(v59)
	return l_ImageButton_0
end
local function v69(v61) --[[ Line: 220 ]] --[[ Name: ConnectButtonEvents ]]
	-- upvalues: v9 (copy), l_GuiService_0 (copy)
	local v62 = v9[v61]
	if v62 and v62.Events then
		local v63 = nil
		do
			local l_v63_0 = v63
			local function v66(v65) --[[ Line: 225 ]] --[[ Name: OnInputEnded ]]
				-- upvalues: l_v63_0 (ref), v62 (copy), v61 (copy)
				if v65 == l_v63_0 then
					l_v63_0 = nil
					v62.Button.Image = "rbxassetid://97166444"
					v62.FunctionToBind(v61, Enum.UserInputState.End, {
						Delta = v65.Delta, 
						KeyCode = v65.KeyCode, 
						Position = v65.Position, 
						UserInputState = Enum.UserInputState.End, 
						UserInputType = v65.UserInputType
					})
				end
			end
			table.insert(v62.Events, v62.Button.InputBegan:Connect(function(v67) --[[ Line: 239 ]]
				-- upvalues: l_v63_0 (ref), v62 (copy), v61 (copy)
				if not l_v63_0 and v67.UserInputType == Enum.UserInputType.Touch and v67.UserInputState == Enum.UserInputState.Begin then
					l_v63_0 = v67
					v62.Button.Image = "rbxassetid://97166756"
					v62.FunctionToBind(v61, Enum.UserInputState.Begin, {
						Delta = v67.Delta, 
						KeyCode = v67.KeyCode, 
						Position = v67.Position, 
						UserInputState = Enum.UserInputState.Begin, 
						UserInputType = v67.UserInputType
					})
				end
			end))
			table.insert(v62.Events, v62.Button.InputChanged:Connect(function(v68) --[[ Line: 253 ]]
				-- upvalues: l_v63_0 (ref), v62 (copy), v61 (copy)
				if v68 == l_v63_0 then
					v62.FunctionToBind(v61, Enum.UserInputState.Change, {
						Delta = v68.Delta, 
						KeyCode = v68.KeyCode, 
						Position = v68.Position, 
						UserInputState = Enum.UserInputState.Change, 
						UserInputType = v68.UserInputType
					})
				end
			end))
			table.insert(v62.Events, l_GuiService_0.MenuOpened:Connect(function() --[[ Line: 265 ]]
				-- upvalues: l_v63_0 (ref), v66 (copy)
				if l_v63_0 then
					v66(l_v63_0)
				end
			end))
			table.insert(v62.Events, v62.Button.MouseLeave:Connect(function() --[[ Line: 271 ]]
				-- upvalues: v62 (copy)
				v62.Button.Image = "rbxassetid://97166444"
			end))
			table.insert(v62.Events, v62.Button.InputEnded:Connect(v66))
		end
	end
end
local function v74(v70) --[[ Line: 279 ]] --[[ Name: DisconnectButtonEvents ]]
	-- upvalues: v9 (copy)
	local v71 = v9[v70]
	if v71 and v71.Events and table.getn(v71.Events) > 0 then
		for _, v73 in ipairs(v71.Events) do
			if v73.Connected then
				v73:Disconnect()
			end
		end
		table.clear(v71.Events)
	end
end
local function _(v75) --[[ Line: 291 ]] --[[ Name: Remove ]]
	-- upvalues: v9 (copy), v8 (copy)
	if v9[v75] then
		local v76 = v8[v75]
		if v76 then
			v76.ShaderFrame:Destroy()
			v76.ShadowImage:Destroy()
			v8[v75] = nil
		end
	end
end
local function v83(v78, v79) --[[ Line: 303 ]] --[[ Name: BindContextButton ]]
	-- upvalues: v9 (copy), v74 (copy), v8 (copy), v60 (copy), l_Frame_0 (copy), v69 (copy)
	local v80 = v9[v78]
	local v81 = nil
	if v80 then
		if v80.Events and table.getn(v80.Events) > 0 then
			v74(v78)
		end
		if v80.Button then
			v81 = v80.Button
			v81.Image = "rbxassetid://97166444"
			if v9[v78] then
				local v82 = v8[v78]
				if v82 then
					v82.ShaderFrame:Destroy()
					v82.ShadowImage:Destroy()
					v8[v78] = nil
				end
			end
		else
			v81 = v60(v78)
		end
	else
		v81 = v60(v78)
	end
	v81.Parent = l_Frame_0
	v9[v78] = {
		Button = v81, 
		FunctionToBind = v79, 
		Events = {}
	}
	v69(v78)
end
local function _(v84) --[[ Line: 327 ]] --[[ Name: UnbindContextButton ]]
	-- upvalues: v9 (copy), v8 (copy), v74 (copy)
	local v85 = v9[v84]
	if v85 then
		if v9[v84] then
			local v86 = v8[v84]
			if v86 then
				v86.ShaderFrame:Destroy()
				v86.ShadowImage:Destroy()
				v8[v84] = nil
			end
		end
		v74(v84)
		if v85.Button and v85.Button:IsDescendantOf(game) then
			v85.Button:Destroy()
		end
		v9[v84] = nil
	end
end
v10.BindAction = function(_, v89, v90, v91, ...) --[[ Line: 339 ]] --[[ Name: BindAction ]]
	-- upvalues: l_ContextActionService_0 (copy), v37 (copy), v83 (copy), v9 (copy), v8 (copy), v74 (copy), v11 (copy)
	l_ContextActionService_0:BindAction(v89, v90, false, ...)
	local l_l_ContextActionService_0_BoundActionInfo_0 = l_ContextActionService_0:GetBoundActionInfo(v89)
	if v91 then
		l_l_ContextActionService_0_BoundActionInfo_0.createTouchButton = true
		if v37 then
			v83(v89, v90)
		end
	elseif v37 then
		local v93 = v9[v89]
		if v93 then
			if v9[v89] then
				local v94 = v8[v89]
				if v94 then
					v94.ShaderFrame:Destroy()
					v94.ShadowImage:Destroy()
					v8[v89] = nil
				end
			end
			v74(v89)
			if v93.Button and v93.Button:IsDescendantOf(game) then
				v93.Button:Destroy()
			end
			v9[v89] = nil
		end
	end
	v11[v89] = l_l_ContextActionService_0_BoundActionInfo_0
end
v10.BindActionAtPriority = function(_, v96, v97, v98, v99, ...) --[[ Line: 355 ]] --[[ Name: BindActionAtPriority ]]
	-- upvalues: l_ContextActionService_0 (copy), v37 (copy), v83 (copy), v9 (copy), v8 (copy), v74 (copy), v11 (copy)
	l_ContextActionService_0:BindActionAtPriority(v96, v97, false, v99, ...)
	local l_l_ContextActionService_0_BoundActionInfo_1 = l_ContextActionService_0:GetBoundActionInfo(v96)
	if v98 then
		l_l_ContextActionService_0_BoundActionInfo_1.createTouchButton = true
		if v37 then
			v83(v96, v97)
		end
	elseif v37 then
		local v101 = v9[v96]
		if v101 then
			if v9[v96] then
				local v102 = v8[v96]
				if v102 then
					v102.ShaderFrame:Destroy()
					v102.ShadowImage:Destroy()
					v8[v96] = nil
				end
			end
			v74(v96)
			if v101.Button and v101.Button:IsDescendantOf(game) then
				v101.Button:Destroy()
			end
			v9[v96] = nil
		end
	end
	v11[v96] = l_l_ContextActionService_0_BoundActionInfo_1
end
v10.GetAllBoundActionInfo = function(_) --[[ Line: 371 ]] --[[ Name: GetAllBoundActionInfo ]]
	-- upvalues: v11 (copy)
	return v11
end
v10.GetBoundActionInfo = function(_, v105) --[[ Line: 375 ]] --[[ Name: GetBoundActionInfo ]]
	-- upvalues: v11 (copy)
	return v11[v105]
end
v10.UnbindAction = function(_, v107, _) --[[ Line: 379 ]] --[[ Name: UnbindAction ]]
	-- upvalues: l_ContextActionService_0 (copy), v37 (copy), v9 (copy), v8 (copy), v74 (copy), v11 (copy)
	l_ContextActionService_0:UnbindAction(v107)
	if v37 then
		local v109 = v9[v107]
		if v109 then
			if v9[v107] then
				local v110 = v8[v107]
				if v110 then
					v110.ShaderFrame:Destroy()
					v110.ShadowImage:Destroy()
					v8[v107] = nil
				end
			end
			v74(v107)
			if v109.Button and v109.Button:IsDescendantOf(game) then
				v109.Button:Destroy()
			end
			v9[v107] = nil
		end
	end
	if v11[v107] then
		v11[v107] = nil
	end
end
v10.UnbindAllActions = function(_) --[[ Line: 389 ]] --[[ Name: UnbindAllActions ]]
	-- upvalues: v12 (copy), v11 (copy), l_ContextActionService_0 (copy), v37 (copy), v9 (copy), v8 (copy), v74 (copy)
	for v112 in pairs((v12(v11))) do
		l_ContextActionService_0:UnbindAction(v112)
		if v37 then
			local v113 = v9[v112]
			if v113 then
				if v9[v112] then
					local v114 = v8[v112]
					if v114 then
						v114.ShaderFrame:Destroy()
						v114.ShadowImage:Destroy()
						v8[v112] = nil
					end
				end
				v74(v112)
				if v113.Button and v113.Button:IsDescendantOf(game) then
					v113.Button:Destroy()
				end
				v9[v112] = nil
			end
		end
		v11[v112] = nil
	end
end
v10.GetButton = function(_, v116) --[[ Line: 399 ]] --[[ Name: GetButton ]]
	-- upvalues: v37 (copy), v9 (copy), l_Frame_0 (copy)
	if v37 then
		local v117 = v9[v116]
		if v117 then
			return v117.Button or l_Frame_0:WaitForChild(v116 .. "Button")
		end
	end
	return nil
end
if v37 then
	local v118 = nil
	do
		local l_v118_0 = v118
		local function v127(v120) --[[ Line: 411 ]] --[[ Name: OnPlayerGuiChildAdded ]]
			-- upvalues: l_v118_0 (ref)
			if v120:IsA("ScreenGui") and v120.Name == "TouchGui" then
				local v121 = v120:WaitForChild("TouchControlFrame", 5)
				if v121 and v121:IsA("Frame") then
					if l_v118_0 then
						if l_v118_0.Connected then
							l_v118_0:Disconnect()
						end
						l_v118_0 = nil
					end
					local function v124(v122) --[[ Line: 427 ]] --[[ Name: OnTouchControlFrameChildAdded ]]
						if v122:IsA("ImageButton") and v122.Name == "JumpButton" then
							local v123 = v122:FindFirstChildWhichIsA("UICorner") or Instance.new("UICorner")
							v123.CornerRadius = UDim.new(1, 0)
							v123.Archivable = false
							v123.Parent = v122
						end
					end
					for _, v126 in ipairs(v121:GetChildren()) do
						task.spawn(v124, v126)
					end
					l_v118_0 = v121.ChildAdded:Connect(v124)
				end
			end
		end
		for _, v129 in ipairs(l_PlayerGui_0:GetChildren()) do
			task.spawn(v127, v129)
		end
		l_PlayerGui_0.ChildAdded:Connect(v127)
	end
end
return v10