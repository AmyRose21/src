--!strict
-- [PUENTE PURSUITCORE] rigAdapter ============================================
-- Cross-rig part queries + tolerant animation loading for a game where R6
-- (TD natives) and R15 (PursuitCore natives) coexist.
--
-- NEVER converts a model. It only TRANSLATES lookups:
--   R6 name -> R15 equivalents and vice versa, plus a recursive "find the
--   core part wherever it lives" (nested rigs like Dante's).
-- ============================================================================

local adapter = {}

-- R6 part name -> its R15 equivalents (in a full R15 rig).
adapter.R6_TO_R15 = {
	Torso = { "UpperTorso", "LowerTorso" },
	Head = { "Head" },
	["Left Arm"] = { "LeftUpperArm", "LeftLowerArm", "LeftHand" },
	["Right Arm"] = { "RightUpperArm", "RightLowerArm", "RightHand" },
	["Left Leg"] = { "LeftUpperLeg", "LeftLowerLeg", "LeftFoot" },
	["Right Leg"] = { "RightUpperLeg", "RightLowerLeg", "RightFoot" },
	HumanoidRootPart = { "HumanoidRootPart" },
}

-- R15 part name -> the R6 part that covers the same body area.
adapter.R15_TO_R6 = {
	UpperTorso = "Torso",
	LowerTorso = "Torso",
	Head = "Head",
	LeftUpperArm = "Left Arm",
	LeftLowerArm = "Left Arm",
	LeftHand = "Left Arm",
	RightUpperArm = "Right Arm",
	RightLowerArm = "Right Arm",
	RightHand = "Right Arm",
	LeftUpperLeg = "Left Leg",
	LeftLowerLeg = "Left Leg",
	LeftFoot = "Left Leg",
	RightUpperLeg = "Right Leg",
	RightLowerLeg = "Right Leg",
	RightFoot = "Right Leg",
	HumanoidRootPart = "HumanoidRootPart",
}

-- Find a body part no matter how deep it is (nested rigs, folders, buffers).
-- Returns the first BasePart whose name matches, searching recursively.
function adapter.findCorePart(character: Instance?, partName: string): BasePart?
	if not character then
		return nil
	end
	local direct = character:FindFirstChild(partName)
	if direct and direct:IsA("BasePart") then
		return direct
	end
	local deep = character:FindFirstChild(partName, true)
	if deep and deep:IsA("BasePart") then
		return deep
	end
	return nil
end

-- Given a part name in EITHER convention, return the best matching BasePart
-- inside this character (tries the name as given, then the translation).
function adapter.findEquivalent(character: Instance?, partName: string): BasePart?
	if not character then
		return nil
	end
	local found = adapter.findCorePart(character, partName)
	if found then
		return found
	end
	local asR15List = adapter.R6_TO_R15[partName]
	if asR15List then
		for _, name in ipairs(asR15List) do
			local part = adapter.findCorePart(character, name)
			if part then
				return part
			end
		end
	end
	local asR6 = adapter.R15_TO_R6[partName]
	if asR6 then
		return adapter.findCorePart(character, asR6)
	end
	return nil
end

-- Tolerant animation loader. Resolves the target Animator this way:
--   1. explicit rig Model's Humanoid.Animator (nested PursuitCore rigs),
--   2. character's own Humanoid.Animator (TD natives),
--   3. creates the Animator if the Humanoid exists but lacks one.
-- Optionally honours the original game's "<rig>.Animations" override: if the
-- rig contains an "Animations" folder with a child named <animName>, that
-- Animation instance is used as-is (works both rigs, like AnimHandler).
function adapter.loadAnimation(character: Instance?, animationId: number?, animName: string?, rig: Instance?)
	if not character then
		return nil
	end
	if not animationId or animationId <= 0 then
		return nil
	end

	-- target humanoid: nested rig first, then the character itself
	local humanoid = nil
	if rig and rig:IsA("Model") then
		humanoid = rig:FindFirstChildOfClass("Humanoid")
	end
	if not humanoid then
		humanoid = character:FindFirstChildOfClass("Humanoid")
	end
	if not humanoid then
		return nil
	end

	local animator = humanoid:FindFirstChildOfClass("Animator")
	if not animator then
		animator = Instance.new("Animator")
		animator.Parent = humanoid
	end

	local animationInstance: Animation? = nil
	-- original AnimHandler behaviour: <rig>.Animations named override
	local animFolderHost = rig or character
	local animFolder = animFolderHost:FindFirstChild("Animations")
	if animFolder and animName then
		local named = animFolder:FindFirstChild(animName)
		if named and named:IsA("Animation") then
			animationInstance = named
		end
	end
	if not animationInstance then
		animationInstance = Instance.new("Animation")
		animationInstance.AnimationId = "rbxassetid://" .. tostring(animationId)
	end

	local ok, track = pcall(function()
		return animator:LoadAnimation(animationInstance)
	end)
	if ok and track then
		return track
	end
	return nil
end

return adapter
