-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

-- Decompiled with Bunni.lol Decompiler

local v_u_parent = script.Parent
local v_torso = v_u_parent:WaitForChild("Torso")
local v_u_right_shoulder = v_torso:WaitForChild("Right Shoulder")
local v_u_left_shoulder = v_torso:WaitForChild("Left Shoulder")
local v_u_right_hip = v_torso:WaitForChild("Right Hip")
local v_u_left_hip = v_torso:WaitForChild("Left Hip")
v_torso:WaitForChild("Neck")
local v_u_humanoid = v_u_parent:WaitForChild("Humanoid")
local v_u1 = {}
local v_u2 = {
	["idle"] = {
		{
			["id"] = "http://www.roblox.com/asset/?id=180435571",
			["weight"] = 9
		},
		{
			["id"] = "http://www.roblox.com/asset/?id=180435792",
			["weight"] = 1
		}
	},
	["walk"] = {
		{
			["id"] = "http://www.roblox.com/asset/?id=180426354",
			["weight"] = 10
		}
	},
	["run"] = {
		{
			["id"] = "http://www.roblox.com/asset/?id=252557606",
			["weight"] = 10
		}
	},
	["jump"] = {
		{
			["id"] = "http://www.roblox.com/asset/?id=125750702",
			["weight"] = 10
		}
	},
	["fall"] = {
		{
			["id"] = "http://www.roblox.com/asset/?id=180436148",
			["weight"] = 10
		}
	},
	["climb"] = {
		{
			["id"] = "http://www.roblox.com/asset/?id=180436334",
			["weight"] = 10
		}
	},
	["sit"] = {
		{
			["id"] = "http://www.roblox.com/asset/?id=178130996",
			["weight"] = 10
		}
	},
	["toolnone"] = {
		{
			["id"] = "http://www.roblox.com/asset/?id=182393478",
			["weight"] = 10
		}
	},
	["toolslash"] = {
		{
			["id"] = "http://www.roblox.com/asset/?id=129967390",
			["weight"] = 10
		}
	},
	["toollunge"] = {
		{
			["id"] = "http://www.roblox.com/asset/?id=129967478",
			["weight"] = 10
		}
	},
	["wave"] = {
		{
			["id"] = "http://www.roblox.com/asset/?id=128777973",
			["weight"] = 10
		}
	},
	["point"] = {
		{
			["id"] = "http://www.roblox.com/asset/?id=128853357",
			["weight"] = 10
		}
	},
	["dance1"] = {
		{
			["id"] = "http://www.roblox.com/asset/?id=182435998",
			["weight"] = 10
		},
		{
			["id"] = "http://www.roblox.com/asset/?id=182491037",
			["weight"] = 10
		},
		{
			["id"] = "http://www.roblox.com/asset/?id=182491065",
			["weight"] = 10
		}
	},
	["dance2"] = {
		{
			["id"] = "http://www.roblox.com/asset/?id=182436842",
			["weight"] = 10
		},
		{
			["id"] = "http://www.roblox.com/asset/?id=182491248",
			["weight"] = 10
		},
		{
			["id"] = "http://www.roblox.com/asset/?id=182491277",
			["weight"] = 10
		}
	},
	["dance3"] = {
		{
			["id"] = "http://www.roblox.com/asset/?id=182436935",
			["weight"] = 10
		},
		{
			["id"] = "http://www.roblox.com/asset/?id=182491368",
			["weight"] = 10
		},
		{
			["id"] = "http://www.roblox.com/asset/?id=182491423",
			["weight"] = 10
		}
	},
	["laugh"] = {
		{
			["id"] = "http://www.roblox.com/asset/?id=129423131",
			["weight"] = 10
		}
	},
	["cheer"] = {
		{
			["id"] = "http://www.roblox.com/asset/?id=129423030",
			["weight"] = 10
		}
	}
}
function configureAnimationSet(arg1, arg2)
	-- upvalues: (copy) v_u1
	if v_u1[arg1] ~= nil then
		for _, v1 in pairs(v_u1[arg1].connections) do
			v1:disconnect()
		end
	end
	v_u1[arg1] = {}
	v_u1[arg1].count = 0
	v_u1[arg1].totalWeight = 0
	v_u1[arg1].connections = {}
	local v2 = script:FindFirstChild(arg1)
	if v2 ~= nil then
		table.insert(v_u1[arg1].connections, v2.ChildAdded:connect(function(_)
			-- upvalues: (copy) arg1, (copy) arg2
			configureAnimationSet(arg1, arg2)
		end))
		table.insert(v_u1[arg1].connections, v2.ChildRemoved:connect(function(_)
			-- upvalues: (copy) arg1, (copy) arg2
			configureAnimationSet(arg1, arg2)
		end))
		local v3 = 1
		for _, v4 in pairs(v2:GetChildren()) do
			if v4:IsA("Animation") then
				table.insert(v_u1[arg1].connections, v4.Changed:connect(function(_)
					-- upvalues: (copy) arg1, (copy) arg2
					configureAnimationSet(arg1, arg2)
				end))
				v_u1[arg1][v3] = {}
				v_u1[arg1][v3].anim = v4
				local v_weight = v4:FindFirstChild("Weight")
				if v_weight == nil then
					v_u1[arg1][v3].weight = 1
				else
					v_u1[arg1][v3].weight = v_weight.Value
				end
				v_u1[arg1].count = v_u1[arg1].count + 1
				v_u1[arg1].totalWeight = v_u1[arg1].totalWeight + v_u1[arg1][v3].weight
				v3 = v3 + 1
			end
		end
	end
	if v_u1[arg1].count <= 0 then
		for v5, v6 in pairs(arg2) do
			v_u1[arg1][v5] = {}
			v_u1[arg1][v5].anim = Instance.new("Animation")
			v_u1[arg1][v5].anim.Name = arg1
			v_u1[arg1][v5].anim.AnimationId = v6.id
			v_u1[arg1][v5].weight = v6.weight
			v_u1[arg1].count = v_u1[arg1].count + 1
			v_u1[arg1].totalWeight = v_u1[arg1].totalWeight + v6.weight
		end
	end
end
function scriptChildModified(arg1)
	-- upvalues: (copy) v_u2
	local v1 = v_u2[arg1.Name]
	if v1 ~= nil then
		configureAnimationSet(arg1.Name, v1)
	end
end
script.ChildAdded:connect(scriptChildModified)
script.ChildRemoved:connect(scriptChildModified)
local v_u3 = 0
local v_u4 = {
	["wave"] = false,
	["point"] = false,
	["dance1"] = true,
	["dance2"] = true,
	["dance3"] = true,
	["laugh"] = false,
	["cheer"] = false
}
local v_u5 = nil
local v_u6 = nil
local v_u7 = nil
local v_u8 = 1
local v_u9 = { "dance1", "dance2", "dance3" }
local v_u_standing = "Standing"
local v_u10 = ""
for v11, v12 in pairs(v_u2) do
	configureAnimationSet(v11, v12)
end
local v_u_none = "None"
local v_u13 = 0
local v_u14 = 0
function stopAllAnimations()
	-- upvalues: (ref) v_u10, (copy) v_u4, (ref) v_u5, (ref) v_u6, (ref) v_u7
	local v1 = v_u10
	local v2 = v_u4[v1] ~= nil and v_u4[v1] == false and "idle" or v1
	v_u10 = ""
	v_u5 = nil
	if v_u6 ~= nil then
		v_u6:disconnect()
	end
	if v_u7 ~= nil then
		v_u7:Stop()
		v_u7:Destroy()
		v_u7 = nil
	end
	return v2
end
function setAnimationSpeed(arg1)
	-- upvalues: (ref) v_u8, (ref) v_u7
	if arg1 ~= v_u8 then
		v_u7:AdjustSpeed(arg1)
	end
end
function keyFrameReachedFunc(arg1)
	-- upvalues: (ref) v_u10, (copy) v_u4, (ref) v_u8, (copy) v_u_humanoid
	if arg1 == "End" then
		local v1 = v_u10
		playAnimation(v_u4[v1] ~= nil and v_u4[v1] == false and "idle" or v1, 0, v_u_humanoid)
		setAnimationSpeed(v_u8)
	end
end
function playAnimation(arg1, arg2, arg3)
	-- upvalues: (copy) v_u1, (ref) v_u5, (ref) v_u7, (ref) v_u8, (ref) v_u10, (ref) v_u6
	local v_random = math.random(1, v_u1[arg1].totalWeight)
	local v1 = 1
	while v_u1[arg1][v1].weight < v_random do
		v_random = v_random - v_u1[arg1][v1].weight
		v1 = v1 + 1
	end
	local v_anim = v_u1[arg1][v1].anim
	if v_anim ~= v_u5 then
		if v_u7 ~= nil then
			v_u7:Stop(arg2)
			v_u7:Destroy()
		end
		v_u8 = 1
		v_u7 = arg3:LoadAnimation(v_anim)
		v_u7.Priority = Enum.AnimationPriority.Core
		v_u7:Play(arg2)
		v_u10 = arg1
		v_u5 = v_anim
		if v_u6 ~= nil then
			v_u6:disconnect()
		end
		v_u6 = v_u7.KeyframeReached:connect(keyFrameReachedFunc)
	end
end
local v_u15 = ""
local v_u16 = nil
local v_u17 = nil
local v_u18 = nil
function toolKeyFrameReachedFunc(arg1)
	-- upvalues: (ref) v_u15, (copy) v_u_humanoid
	if arg1 == "End" then
		playToolAnimation(v_u15, 0, v_u_humanoid)
	end
end
function playToolAnimation(arg1, arg2, arg3, arg4)
	-- upvalues: (copy) v_u1, (ref) v_u17, (ref) v_u16, (ref) v_u15, (ref) v_u18
	local v_random = math.random(1, v_u1[arg1].totalWeight)
	local v1 = 1
	while v_u1[arg1][v1].weight < v_random do
		v_random = v_random - v_u1[arg1][v1].weight
		v1 = v1 + 1
	end
	local v_anim = v_u1[arg1][v1].anim
	if v_u17 ~= v_anim then
		if v_u16 ~= nil then
			v_u16:Stop()
			v_u16:Destroy()
			arg2 = 0
		end
		v_u16 = arg3:LoadAnimation(v_anim)
		if arg4 then
			v_u16.Priority = arg4
		end
		v_u16:Play(arg2)
		v_u15 = arg1
		v_u17 = v_anim
		v_u18 = v_u16.KeyframeReached:connect(toolKeyFrameReachedFunc)
	end
end
function stopToolAnimations()
	-- upvalues: (ref) v_u15, (ref) v_u18, (ref) v_u17, (ref) v_u16
	local v1 = v_u15
	if v_u18 ~= nil then
		v_u18:disconnect()
	end
	v_u15 = ""
	v_u17 = nil
	if v_u16 ~= nil then
		v_u16:Stop()
		v_u16:Destroy()
		v_u16 = nil
	end
	return v1
end
function onRunning(arg1)
	-- upvalues: (ref) v_u3, (copy) v_u_humanoid, (ref) v_u5, (ref) v_u_standing, (copy) v_u4, (ref) v_u10
	v_u3 = arg1
	if arg1 > 0.01 then
		if arg1 > 20 then
			playAnimation("run", 0.1, v_u_humanoid)
		else
			playAnimation("walk", 0.1, v_u_humanoid)
		end
		if v_u5 and (v_u5.AnimationId == "http://www.roblox.com/asset/?id=180426354" or v_u5.AnimationId == "http://www.roblox.com/asset/?id=252557606") then
			if arg1 > 20 then
				setAnimationSpeed(arg1 / 29)
			else
				setAnimationSpeed(arg1 / 14.5)
			end
		end
		v_u_standing = "Running"
	elseif v_u4[v_u10] == nil then
		playAnimation("idle", 0.1, v_u_humanoid)
		v_u_standing = "Standing"
	end
end
function onDied()
	-- upvalues: (ref) v_u_standing
	v_u_standing = "Dead"
end
function onJumping()
	-- upvalues: (copy) v_u_humanoid, (ref) v_u14, (ref) v_u_standing
	playAnimation("jump", 0.1, v_u_humanoid)
	v_u14 = 0.3
	v_u_standing = "Jumping"
end
function onClimbing(arg1)
	-- upvalues: (copy) v_u_humanoid, (ref) v_u_standing
	playAnimation("climb", 0.1, v_u_humanoid)
	setAnimationSpeed(arg1 / 12)
	v_u_standing = "Climbing"
end
function onGettingUp()
	-- upvalues: (ref) v_u_standing
	v_u_standing = "GettingUp"
end
function onFreeFall()
	-- upvalues: (ref) v_u14, (copy) v_u_humanoid, (ref) v_u_standing
	if v_u14 <= 0 then
		playAnimation("fall", 0.3, v_u_humanoid)
	end
	v_u_standing = "FreeFall"
end
function onFallingDown()
	-- upvalues: (ref) v_u_standing
	v_u_standing = "FallingDown"
end
function onSeated()
	-- upvalues: (ref) v_u_standing
	v_u_standing = "Seated"
end
function onPlatformStanding()
	-- upvalues: (ref) v_u_standing
	v_u_standing = "PlatformStanding"
end
function onSwimming(arg1)
	-- upvalues: (ref) v_u_standing
	if arg1 > 0 then
		v_u_standing = "Running"
	else
		v_u_standing = "Standing"
	end
end
function getTool()
	-- upvalues: (copy) v_u_parent
	for _, v1 in ipairs(v_u_parent:GetChildren()) do
		if v1.className == "Tool" then
			return v1
		end
	end
	return nil
end
function getToolAnim(arg1)
	for _, v1 in ipairs(arg1:GetChildren()) do
		if v1.Name == "toolanim" and v1.className == "StringValue" then
			return v1
		end
	end
	return nil
end
function animateTool()
	-- upvalues: (ref) v_u_none, (copy) v_u_humanoid
	if v_u_none == "None" then
		playToolAnimation("toolnone", 0.1, v_u_humanoid, Enum.AnimationPriority.Idle)
		return
	elseif v_u_none == "Slash" then
		playToolAnimation("toolslash", 0, v_u_humanoid, Enum.AnimationPriority.Action)
		return
	elseif v_u_none == "Lunge" then
		playToolAnimation("toollunge", 0, v_u_humanoid, Enum.AnimationPriority.Action)
	end
end
function moveSit()
	-- upvalues: (copy) v_u_right_shoulder, (copy) v_u_left_shoulder, (copy) v_u_right_hip, (copy) v_u_left_hip
	v_u_right_shoulder.MaxVelocity = 0.15
	v_u_left_shoulder.MaxVelocity = 0.15
	v_u_right_shoulder:SetDesiredAngle(1.57)
	v_u_left_shoulder:SetDesiredAngle(-1.57)
	v_u_right_hip:SetDesiredAngle(1.57)
	v_u_left_hip:SetDesiredAngle(-1.57)
end
local v_u19 = 0
function move(arg1)
	-- upvalues: (ref) v_u19, (ref) v_u14, (ref) v_u_standing, (copy) v_u_humanoid, (ref) v_u3, (copy) v_u_right_shoulder, (copy) v_u_left_shoulder, (copy) v_u_right_hip, (copy) v_u_left_hip, (ref) v_u_none, (ref) v_u13, (ref) v_u17
	local v1 = 1
	local v2 = 1
	local v3 = arg1 - v_u19
	v_u19 = arg1
	local v4 = false
	if v_u14 > 0 then
		v_u14 = v_u14 - v3
	end
	if v_u_standing == "FreeFall" and v_u14 <= 0 then
		playAnimation("fall", 0.3, v_u_humanoid)
	else
		if v_u_standing == "Seated" then
			playAnimation("sit", 0.5, v_u_humanoid)
			return
		end
		if v_u_standing == "Running" then
			if v_u3 > 20 then
				playAnimation("run", 0.1, v_u_humanoid)
			else
				playAnimation("walk", 0.1, v_u_humanoid)
			end
		elseif v_u_standing == "Dead" or (v_u_standing == "GettingUp" or (v_u_standing == "FallingDown" or (v_u_standing == "Seated" or v_u_standing == "PlatformStanding"))) then
			stopAllAnimations()
			v4 = true
			v2 = 1
			v1 = 0.1
		end
	end
	if v4 then
		local v5 = v1 * math.sin(arg1 * v2)
		v_u_right_shoulder:SetDesiredAngle(v5 + 0)
		v_u_left_shoulder:SetDesiredAngle(v5 - 0)
		v_u_right_hip:SetDesiredAngle(-v5)
		v_u_left_hip:SetDesiredAngle(-v5)
	end
	local v6 = getTool()
	if v6 and v6:FindFirstChild("Handle") then
		local v7 = getToolAnim(v6)
		if v7 then
			v_u_none = v7.Value
			v7.Parent = nil
			v_u13 = arg1 + 0.3
		end
		if v_u13 < arg1 then
			v_u13 = 0
			v_u_none = "None"
		end
		animateTool()
	else
		stopToolAnimations()
		v_u_none = "None"
		v_u17 = nil
		v_u13 = 0
	end
end
v_u_humanoid.Died:connect(onDied)
v_u_humanoid.Running:connect(onRunning)
v_u_humanoid.Jumping:connect(onJumping)
v_u_humanoid.Climbing:connect(onClimbing)
v_u_humanoid.GettingUp:connect(onGettingUp)
v_u_humanoid.FreeFalling:connect(onFreeFall)
v_u_humanoid.FallingDown:connect(onFallingDown)
v_u_humanoid.Seated:connect(onSeated)
v_u_humanoid.PlatformStanding:connect(onPlatformStanding)
v_u_humanoid.Swimming:connect(onSwimming)
game:GetService("Players").LocalPlayer.Chatted:connect(function(arg1)
	-- upvalues: (copy) v_u9, (ref) v_u_standing, (copy) v_u4, (copy) v_u_humanoid
	local v1 = ""
	if arg1 == "/e dance" then
		v1 = v_u9[math.random(1, #v_u9)]
	elseif string.sub(arg1, 1, 3) == "/e " then
		v1 = string.sub(arg1, 4)
	elseif string.sub(arg1, 1, 7) == "/emote " then
		v1 = string.sub(arg1, 8)
	end
	if v_u_standing == "Standing" and v_u4[v1] ~= nil then
		playAnimation(v1, 0.1, v_u_humanoid)
	end
end)
playAnimation("idle", 0.1, v_u_humanoid)
local _ = "Standing"
while v_u_parent.Parent ~= nil do
	local _, v20 = wait(0.1)
	move(v20)
end