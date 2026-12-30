--[[
    VANILLA EXE · ANIMATION  (client side)

    Decompiled copy of the classic Roblox R6 "Animate" LocalScript, kept
    behaviour-identical and only renamed. It drives the vanilla EXE rig
    (script.Parent, an R6 model with a Torso and a Humanoid): it builds the
    animation sets (idle, walk, run, jump, fall, climb, sit, tool and emote
    animations) from the ids below or from child containers of the same name,
    plays them through the Humanoid, animates the shoulder / hip joints while the
    rig is dead, getting up, falling down, seated or platform standing, plays
    the tool animations, and reacts to the chat emotes (/e dance, /e wave ...).

    Runs without parameters. This script exists as two byte-identical copies
    (keep them identical):
      Workspace/characters/vanilla/anim.client.luau
      ReplicatedStorage/dummies/continue/vanillaexe/anim.client.luau
]]
local figure = script.Parent
local torso = figure:WaitForChild("Torso")
local rightShoulder = torso:WaitForChild("Right Shoulder")
local leftShoulder = torso:WaitForChild("Left Shoulder")
local rightHip = torso:WaitForChild("Right Hip")
local leftHip = torso:WaitForChild("Left Hip")
torso:WaitForChild("Neck")
local humanoid = figure:WaitForChild("Humanoid")
local animTable = {}
local animNames = {
	["idle"] = {
		{ ["id"] = "http://www.roblox.com/asset/?id=180435571", ["weight"] = 9 },
		{ ["id"] = "http://www.roblox.com/asset/?id=180435792", ["weight"] = 1 }
	},
	["walk"] = {
		{ ["id"] = "http://www.roblox.com/asset/?id=180426354", ["weight"] = 10 }
	},
	["run"] = {
		{ ["id"] = "http://www.roblox.com/asset/?id=252557606", ["weight"] = 10 }
	},
	["jump"] = {
		{ ["id"] = "http://www.roblox.com/asset/?id=125750702", ["weight"] = 10 }
	},
	["fall"] = {
		{ ["id"] = "http://www.roblox.com/asset/?id=180436148", ["weight"] = 10 }
	},
	["climb"] = {
		{ ["id"] = "http://www.roblox.com/asset/?id=180436334", ["weight"] = 10 }
	},
	["sit"] = {
		{ ["id"] = "http://www.roblox.com/asset/?id=178130996", ["weight"] = 10 }
	},
	["toolnone"] = {
		{ ["id"] = "http://www.roblox.com/asset/?id=182393478", ["weight"] = 10 }
	},
	["toolslash"] = {
		{ ["id"] = "http://www.roblox.com/asset/?id=129967390", ["weight"] = 10 }
	},
	["toollunge"] = {
		{ ["id"] = "http://www.roblox.com/asset/?id=129967478", ["weight"] = 10 }
	},
	["wave"] = {
		{ ["id"] = "http://www.roblox.com/asset/?id=128777973", ["weight"] = 10 }
	},
	["point"] = {
		{ ["id"] = "http://www.roblox.com/asset/?id=128853357", ["weight"] = 10 }
	},
	["dance1"] = {
		{ ["id"] = "http://www.roblox.com/asset/?id=182435998", ["weight"] = 10 },
		{ ["id"] = "http://www.roblox.com/asset/?id=182491037", ["weight"] = 10 },
		{ ["id"] = "http://www.roblox.com/asset/?id=182491065", ["weight"] = 10 }
	},
	["dance2"] = {
		{ ["id"] = "http://www.roblox.com/asset/?id=182436842", ["weight"] = 10 },
		{ ["id"] = "http://www.roblox.com/asset/?id=182491248", ["weight"] = 10 },
		{ ["id"] = "http://www.roblox.com/asset/?id=182491277", ["weight"] = 10 }
	},
	["dance3"] = {
		{ ["id"] = "http://www.roblox.com/asset/?id=182436935", ["weight"] = 10 },
		{ ["id"] = "http://www.roblox.com/asset/?id=182491368", ["weight"] = 10 },
		{ ["id"] = "http://www.roblox.com/asset/?id=182491423", ["weight"] = 10 }
	},
	["laugh"] = {
		{ ["id"] = "http://www.roblox.com/asset/?id=129423131", ["weight"] = 10 }
	},
	["cheer"] = {
		{ ["id"] = "http://www.roblox.com/asset/?id=129423030", ["weight"] = 10 }
	}
}

-- Fills animTable[name]: the Animation children of a child of this script called
-- `name` (each one optionally with a Weight child, default weight 1), or the
-- default `fileList` ({ id, weight } entries) when there is none.
function configureAnimationSet(name, fileList)
	if animTable[name] ~= nil then
		for _, connection in pairs(animTable[name].connections) do
			connection:disconnect()
		end
	end
	animTable[name] = {}
	animTable[name].count = 0
	animTable[name].totalWeight = 0
	animTable[name].connections = {}
	local config = script:FindFirstChild(name)
	if config ~= nil then
		-- any change of the container or of one of its animations rebuilds the set
		table.insert(animTable[name].connections, config.ChildAdded:connect(function(_)
			configureAnimationSet(name, fileList)
		end))
		table.insert(animTable[name].connections, config.ChildRemoved:connect(function(_)
			configureAnimationSet(name, fileList)
		end))
		local idx = 1
		for _, childPart in pairs(config:GetChildren()) do
			if childPart:IsA("Animation") then
				table.insert(animTable[name].connections, childPart.Changed:connect(function(_)
					configureAnimationSet(name, fileList)
				end))
				animTable[name][idx] = {}
				animTable[name][idx].anim = childPart
				local weightObject = childPart:FindFirstChild("Weight")
				if weightObject == nil then
					animTable[name][idx].weight = 1
				else
					animTable[name][idx].weight = weightObject.Value
				end
				animTable[name].count = animTable[name].count + 1
				animTable[name].totalWeight = animTable[name].totalWeight + animTable[name][idx].weight
				idx = idx + 1
			end
		end
	end
	if animTable[name].count <= 0 then
		for idx, anim in pairs(fileList) do
			animTable[name][idx] = {}
			animTable[name][idx].anim = Instance.new("Animation")
			animTable[name][idx].anim.Name = name
			animTable[name][idx].anim.AnimationId = anim.id
			animTable[name][idx].weight = anim.weight
			animTable[name].count = animTable[name].count + 1
			animTable[name].totalWeight = animTable[name].totalWeight + anim.weight
		end
	end
end

-- a child of this script named like an animation set was added or removed
function scriptChildModified(child)
	local fileList = animNames[child.Name]
	if fileList ~= nil then
		configureAnimationSet(child.Name, fileList)
	end
end
script.ChildAdded:connect(scriptChildModified)
script.ChildRemoved:connect(scriptChildModified)
local userSpeed = 0
-- emotes that loop while played are true; the others (false) fall back to "idle"
local emotesNames = {
	["wave"] = false,
	["point"] = false,
	["dance1"] = true,
	["dance2"] = true,
	["dance3"] = true,
	["laugh"] = false,
	["cheer"] = false
}
local currentAnimInstance = nil
local currentAnimKeyframeHandler = nil
local currentAnimTrack = nil
local currentAnimSpeed = 1
local emoteNames = { "dance1", "dance2", "dance3" }
local pose = "Standing"
local currentAnim = ""
for name, fileList in pairs(animNames) do
	configureAnimationSet(name, fileList)
end
local toolAnim = "None"
local toolAnimTime = 0
local jumpAnimTime = 0

-- stops the current animation and returns the set to play next (a non-looping
-- emote is replaced by "idle")
function stopAllAnimations()
	local anim = currentAnim
	local animName = emotesNames[anim] ~= nil and emotesNames[anim] == false and "idle" or anim
	currentAnim = ""
	currentAnimInstance = nil
	if currentAnimKeyframeHandler ~= nil then
		currentAnimKeyframeHandler:disconnect()
	end
	if currentAnimTrack ~= nil then
		currentAnimTrack:Stop()
		currentAnimTrack:Destroy()
		currentAnimTrack = nil
	end
	return animName
end
function setAnimationSpeed(speed)
	if speed ~= currentAnimSpeed then
		currentAnimTrack:AdjustSpeed(speed)
	end
end

-- the end of a non-looping emote goes back to "idle" at the normal speed
function keyFrameReachedFunc(frameName)
	if frameName == "End" then
		local anim = currentAnim
		playAnimation(emotesNames[anim] ~= nil and emotesNames[anim] == false and "idle" or anim, 0, humanoid)
		setAnimationSpeed(currentAnimSpeed)
	end
end

-- plays a random animation of the set `animName`, chosen by weight
function playAnimation(animName, transitionTime, humanoid)
	local randomWeight = math.random(1, animTable[animName].totalWeight)
	local animIndex = 1
	while animTable[animName][animIndex].weight < randomWeight do
		randomWeight = randomWeight - animTable[animName][animIndex].weight
		animIndex = animIndex + 1
	end
	local anim = animTable[animName][animIndex].anim
	if anim ~= currentAnimInstance then
		if currentAnimTrack ~= nil then
			currentAnimTrack:Stop(transitionTime)
			currentAnimTrack:Destroy()
		end
		currentAnimSpeed = 1
		currentAnimTrack = humanoid:LoadAnimation(anim)
		currentAnimTrack.Priority = Enum.AnimationPriority.Core
		currentAnimTrack:Play(transitionTime)
		currentAnim = animName
		currentAnimInstance = anim
		if currentAnimKeyframeHandler ~= nil then
			currentAnimKeyframeHandler:disconnect()
		end
		currentAnimKeyframeHandler = currentAnimTrack.KeyframeReached:connect(keyFrameReachedFunc)
	end
end
local toolAnimName = ""
local toolAnimTrack = nil
local toolAnimInstance = nil
local toolAnimKeyframeHandler = nil
function toolKeyFrameReachedFunc(frameName)
	if frameName == "End" then
		playToolAnimation(toolAnimName, 0, humanoid)
	end
end

-- plays a random animation of the set `animName` (chosen by weight) as a tool
-- animation with the given priority
function playToolAnimation(animName, transitionTime, humanoid, priority)
	local randomWeight = math.random(1, animTable[animName].totalWeight)
	local animIndex = 1
	while animTable[animName][animIndex].weight < randomWeight do
		randomWeight = randomWeight - animTable[animName][animIndex].weight
		animIndex = animIndex + 1
	end
	local anim = animTable[animName][animIndex].anim
	if toolAnimInstance ~= anim then
		if toolAnimTrack ~= nil then
			toolAnimTrack:Stop()
			toolAnimTrack:Destroy()
			transitionTime = 0
		end
		toolAnimTrack = humanoid:LoadAnimation(anim)
		if priority then
			toolAnimTrack.Priority = priority
		end
		toolAnimTrack:Play(transitionTime)
		toolAnimName = animName
		toolAnimInstance = anim
		toolAnimKeyframeHandler = toolAnimTrack.KeyframeReached:connect(toolKeyFrameReachedFunc)
	end
end

-- stops the tool animation and returns the tool animation name that was playing
function stopToolAnimations()
	local animName = toolAnimName
	if toolAnimKeyframeHandler ~= nil then
		toolAnimKeyframeHandler:disconnect()
	end
	toolAnimName = ""
	toolAnimInstance = nil
	if toolAnimTrack ~= nil then
		toolAnimTrack:Stop()
		toolAnimTrack:Destroy()
		toolAnimTrack = nil
	end
	return animName
end
function onRunning(speed)
	userSpeed = speed
	if speed > 0.01 then
		if speed > 20 then
			playAnimation("run", 0.1, humanoid)
		else
			playAnimation("walk", 0.1, humanoid)
		end
		-- the default walk / run animations follow the real speed of the character
		if currentAnimInstance
			and (currentAnimInstance.AnimationId == "http://www.roblox.com/asset/?id=180426354"
				or currentAnimInstance.AnimationId == "http://www.roblox.com/asset/?id=252557606") then
			if speed > 20 then
				setAnimationSpeed(speed / 29)
			else
				setAnimationSpeed(speed / 14.5)
			end
		end
		pose = "Running"
	elseif emotesNames[currentAnim] == nil then
		playAnimation("idle", 0.1, humanoid)
		pose = "Standing"
	end
end
function onDied()
	pose = "Dead"
end
function onJumping()
	playAnimation("jump", 0.1, humanoid)
	jumpAnimTime = 0.3
	pose = "Jumping"
end
function onClimbing(speed)
	playAnimation("climb", 0.1, humanoid)
	setAnimationSpeed(speed / 12)
	pose = "Climbing"
end
function onGettingUp()
	pose = "GettingUp"
end
function onFreeFall()
	if jumpAnimTime <= 0 then
		playAnimation("fall", 0.3, humanoid)
	end
	pose = "FreeFall"
end
function onFallingDown()
	pose = "FallingDown"
end
function onSeated()
	pose = "Seated"
end
function onPlatformStanding()
	pose = "PlatformStanding"
end
function onSwimming(speed)
	if speed > 0 then
		pose = "Running"
	else
		pose = "Standing"
	end
end
function getTool()
	for _, child in ipairs(figure:GetChildren()) do
		if child.className == "Tool" then
			return child
		end
	end
	return nil
end
function getToolAnim(tool)
	for _, child in ipairs(tool:GetChildren()) do
		if child.Name == "toolanim" and child.className == "StringValue" then
			return child
		end
	end
	return nil
end
function animateTool()
	if toolAnim == "None" then
		playToolAnimation("toolnone", 0.1, humanoid, Enum.AnimationPriority.Idle)
		return
	elseif toolAnim == "Slash" then
		playToolAnimation("toolslash", 0, humanoid, Enum.AnimationPriority.Action)
		return
	elseif toolAnim == "Lunge" then
		playToolAnimation("toollunge", 0, humanoid, Enum.AnimationPriority.Action)
	end
end
function moveSit()
	rightShoulder.MaxVelocity = 0.15
	leftShoulder.MaxVelocity = 0.15
	rightShoulder:SetDesiredAngle(1.57)
	leftShoulder:SetDesiredAngle(-1.57)
	rightHip:SetDesiredAngle(1.57)
	leftHip:SetDesiredAngle(-1.57)
end
local currentAnimTime = 0

-- called every 0.1 s with the current time: keeps the pose animation playing,
-- swings the joints while the rig cannot animate, and drives the tool animations
function move(time)
	local amplitude = 1
	local frequency = 1
	local deltaTime = time - currentAnimTime
	currentAnimTime = time
	local mustAnimate = false
	if jumpAnimTime > 0 then
		jumpAnimTime = jumpAnimTime - deltaTime
	end
	if pose == "FreeFall" and jumpAnimTime <= 0 then
		playAnimation("fall", 0.3, humanoid)
	else
		if pose == "Seated" then
			playAnimation("sit", 0.5, humanoid)
			return
		end
		if pose == "Running" then
			if userSpeed > 20 then
				playAnimation("run", 0.1, humanoid)
			else
				playAnimation("walk", 0.1, humanoid)
			end
		elseif pose == "Dead"
			or (pose == "GettingUp"
				or (pose == "FallingDown"
					or (pose == "Seated" or pose == "PlatformStanding"))) then
			stopAllAnimations()
			mustAnimate = true
			frequency = 1
			amplitude = 0.1
		end
	end
	if mustAnimate then
		local desiredAngle = amplitude * math.sin(time * frequency)
		rightShoulder:SetDesiredAngle(desiredAngle + 0)
		leftShoulder:SetDesiredAngle(desiredAngle - 0)
		rightHip:SetDesiredAngle(-desiredAngle)
		leftHip:SetDesiredAngle(-desiredAngle)
	end
	local tool = getTool()
	if tool and tool:FindFirstChild("Handle") then
		local animStringValue = getToolAnim(tool)
		if animStringValue then
			toolAnim = animStringValue.Value
			animStringValue.Parent = nil
			toolAnimTime = time + 0.3
		end
		if toolAnimTime < time then
			toolAnimTime = 0
			toolAnim = "None"
		end
		animateTool()
	else
		stopToolAnimations()
		toolAnim = "None"
		toolAnimInstance = nil
		toolAnimTime = 0
	end
end
humanoid.Died:connect(onDied)
humanoid.Running:connect(onRunning)
humanoid.Jumping:connect(onJumping)
humanoid.Climbing:connect(onClimbing)
humanoid.GettingUp:connect(onGettingUp)
humanoid.FreeFalling:connect(onFreeFall)
humanoid.FallingDown:connect(onFallingDown)
humanoid.Seated:connect(onSeated)
humanoid.PlatformStanding:connect(onPlatformStanding)
humanoid.Swimming:connect(onSwimming)
game:GetService("Players").LocalPlayer.Chatted:connect(function(message)
	local emote = ""
	if message == "/e dance" then
		emote = emoteNames[math.random(1, #emoteNames)]
	elseif string.sub(message, 1, 3) == "/e " then
		emote = string.sub(message, 4)
	elseif string.sub(message, 1, 7) == "/emote " then
		emote = string.sub(message, 8)
	end
	if pose == "Standing" and emotesNames[emote] ~= nil then
		playAnimation(emote, 0.1, humanoid)
	end
end)
playAnimation("idle", 0.1, humanoid)
-- dead: duplicate initialiser of the pose ("Standing"); pose is already declared above
local _ = "Standing"
while figure.Parent ~= nil do
	local _, time = wait(0.1)
	move(time)
end
