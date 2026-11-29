--!strict

-- Services
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

-- Reference
local isStudio = RunService:IsStudio()
local remotes = ReplicatedStorage:WaitForChild("remotes")

-- Variables
local expressionRemote = remotes:WaitForChild("expressions")

-- External
expressionRemote.OnServerEvent:Connect(function(player: Player, expressionType: string): ()
	if not player or not player.Parent then
		return
	end

	local character: any = player.Character
	if not character:HasTag("morphed") then
		return
	end

	if character:HasTag("sonicexe") or character:HasTag("metalsonic") then
		return
	end

	-- arms
	local characterArm1 = character:FindFirstChild("arm1")
	local characterArm2 = character:FindFirstChild("arm2")

	-- head
	local characterHead = character:FindFirstChild("head")
	local characterEars = characterHead:FindFirstChild("ears")
	local characterEyes = characterHead:FindFirstChild("eyes")
	local characterFace = characterHead:FindFirstChild("face")
	local characterHair = characterHead:FindFirstChild("hair")
	local characterHeadPart = characterHead:FindFirstChild("head")
	local characterExpressions = characterHead:FindFirstChild("expressions")
	local characterMouths = characterHead:FindFirstChild("mouths")
	local characterWounds = characterHead:FindFirstChild("wounds")

	-- legs
	local characterLeg1 = character:FindFirstChild("leg1")
	local characterLeg2 = character:FindFirstChild("leg2")

	-- torso
	local characterTorso = character:FindFirstChild("torso")

	--[[
		WOUNDS
	]]
	-- head wounds
	if expressionType == "headWounds" then
		local headMeshPart = characterHead:FindFirstChild("head")
		local headBlood = headMeshPart:FindFirstChild("blood")
		if headBlood then
			headBlood.Transparency = 0
		end
	end

	-- mouth blood
	if expressionType == "mouthBlood" then
		if characterWounds then
			local mouthBlood = characterWounds:FindFirstChild("mouthBlood")
			if mouthBlood then
				mouthBlood.Transparency = 0
			end
		end
		return
	end

	-- neck wound
	if expressionType == "neckWound" then
		local torsoMeshPart = character:HasTag("tails") and characterTorso:FindFirstChild("torsoFur") or characterTorso:FindFirstChild("torso")
		if torsoMeshPart then
			local neckWoundDecal = torsoMeshPart:FindFirstChild("neckWound")
			if neckWoundDecal then
				neckWoundDecal.Transparency = 0
			end
		end
		return
	end

	-- nose wound
	if expressionType == "noseWound" then
		if characterWounds then
			local noseBlood = characterWounds:FindFirstChild("noseBlood")
			if noseBlood then
				noseBlood.Transparency = 0
			end
		end
		return
	end

	-- torso blood
	if expressionType == "torsoBlood" then
		local torsoMeshPart = character:HasTag("tails") and characterTorso:FindFirstChild("torsoFur") or characterTorso:FindFirstChild("torso")
		local bloodDecal = torsoMeshPart:FindFirstChild("blood")
		if bloodDecal then
			bloodDecal.Transparency = 0
		end
	end

	--[[
		EYES
	]]
	-- bloodshoot eyes
	if expressionType == "bloodshot" then
		local eyeMeshPart = characterEyes:FindFirstChild("eyes")
		local bloodshotDecal = eyeMeshPart:FindFirstChild("bloodshot")
		if bloodshotDecal then
			bloodshotDecal.Transparency = 0
		end
	end

	-- regular eyes
	if expressionType == "regularEyes" then
		for _, child in pairs(characterEyes.regular:GetChildren()) do
			if child:IsA("MeshPart") then
				child.Transparency = 0
			end
		end

		for _, child in pairs(characterEyes.scared:GetChildren()) do
			if child:IsA("MeshPart") then
				child.Transparency = 1
			end
		end
	end

	-- remove bloodshot eyes
	if expressionType == "removeBloodshot" then
		local eyeMeshPart = characterEyes:FindFirstChild("eyes")
		local bloodshotDecal = eyeMeshPart:FindFirstChild("bloodshot")
		if bloodshotDecal then
			bloodshotDecal.Transparency = 1
		end
	end

	-- scared eyes
	if expressionType == "scaredEyes" then
		for _, child in pairs(characterEyes.regular:GetChildren()) do
			if child:IsA("MeshPart") then
				child.Transparency = 1
			end
		end

		for _, child in pairs(characterEyes.scared:GetChildren()) do
			if child:IsA("MeshPart") then
				child.Transparency = 0
			end
		end
	end

	--[[
		EMOTIONS
	]]
	local emotionsTable = {
		"angry",
		"glad",
		"suprised",
		"sad",
		"happy",
		"worried",
		"tired",
		"enraged",
		"hurt",
	}

	if table.find(emotionsTable, expressionType) then
		local isExpressionFound = false
		for _, child in pairs(characterExpressions:GetDescendants()) do
			if child.Name == expressionType then
				isExpressionFound = true
				break
			end
		end

		if not isExpressionFound then
			return
		end

		-- eyelid handler
		for _, child in pairs(characterExpressions:GetDescendants()) do
			if child:IsA("Folder") then
				if child.Name ~= expressionType then
					for _, descendant in pairs(child:GetDescendants()) do
						if descendant:IsA("MeshPart") then
							descendant.Transparency = 1
						end
					end
				else
					for _, descendant in pairs(child:GetDescendants()) do
						if descendant:IsA("MeshPart") then
							descendant.Transparency = 0
						end
					end
				end
			end
		end 

		-- mouthHandler
		local foundMouth = characterMouths:FindFirstChild(expressionType .. "Mouth")
		if expressionType == "suprised" then
			foundMouth = characterMouths:FindFirstChild("openMouth")
		end

		if foundMouth then
			for _, child in pairs(characterMouths:GetChildren()) do
				child.Transparency = 1
			end

			foundMouth.Transparency = 0
		end
	end
end)