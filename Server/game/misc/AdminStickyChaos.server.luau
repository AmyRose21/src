local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local Players = game:GetService("Players")
local Debris = game:GetService("Debris")

local remotes = ReplicatedStorage:WaitForChild("remotes")
local adminStandRemote = remotes:FindFirstChild("AdminStickyChaosRemote")
if not adminStandRemote then
	adminStandRemote = Instance.new("RemoteEvent")
	adminStandRemote.Name = "AdminStickyChaosRemote"
	adminStandRemote.Parent = remotes
end

local gameFolder = ServerScriptService:WaitForChild("game")
local stunning = require(gameFolder:WaitForChild("stunning"))
local soundEffects = require(gameFolder:WaitForChild("soundEffects"))

local PORTAL_DURATION = 20

-- Lógica Mejorada: Buscar el lado opuesto de una pared usando la Normal
local function getWallOppositeSide(hrpPos: Vector3, hitPosition: Vector3, wallPart: BasePart)
	local rayDir = (hitPosition - hrpPos).Unit
	local rayParams = RaycastParams.new()
	rayParams.FilterType = Enum.RaycastFilterType.Include
	rayParams.FilterDescendantsInstances = {wallPart}

	-- Origen detrás de la pared (15 studs)
	local oppositeOrigin = hitPosition + (rayDir * 15)
	-- Rayo de regreso (hacia la cara opuesta de la pared)
	local backwardDir = -rayDir * 16

	local result = workspace:Raycast(oppositeOrigin, backwardDir, rayParams)
	if result then
		return result.Position, result.Normal
	end
	return nil, nil
end

-- Lógica: Buscar un lugar seguro en el suelo para flotar
local function getSafeRingPosition(basePos)
	local rayParams = RaycastParams.new()
	rayParams.FilterType = Enum.RaycastFilterType.Exclude
	rayParams.FilterDescendantsInstances = {workspace:FindFirstChild("characters") or workspace}

	local floorHit = workspace:Raycast(basePos + Vector3.new(0, 5, 0), Vector3.new(0, -50, 0), rayParams)
	local floorPos = floorHit and floorHit.Position or basePos
	local targetPos = floorPos + Vector3.new(0, 6.5, 0)

	local overlapParams = OverlapParams.new()
	overlapParams.FilterType = Enum.RaycastFilterType.Exclude
	overlapParams.FilterDescendantsInstances = {workspace:FindFirstChild("characters") or workspace}

	local bounds = workspace:GetPartBoundsInRadius(targetPos, 4, overlapParams)
	local isStuck = false
	for _, p in ipairs(bounds) do
		if p.CanCollide and p.Transparency < 1 then
			isStuck = true
			break
		end
	end

	if isStuck then return nil end
	return targetPos
end

local function linkSoundToGroup(soundObj: Sound)
	local sfxGroup = game:GetService("SoundService"):FindFirstChild("soundEffects")
	if sfxGroup then soundObj.SoundGroup = sfxGroup end
end

adminStandRemote.OnServerEvent:Connect(function(player, castData)
	local char = player.Character
	if not char or not char:GetAttribute("IsAmyPrime") then return end
	if char:HasTag("dead") or char:HasTag("stunned") then return end

	local hrp = char:FindFirstChild("HumanoidRootPart")
	if not hrp then return end

	local mode = castData.Mode
	local style = castData.Style or "Portal"
	local mousePos = castData.HitPos
	local mouseTarget = castData.TargetInst
	local targetPlayer = castData.TargetPlayer

	local portalPosA = hrp.Position + (hrp.CFrame.LookVector * 5)
	local portalPosB = nil

	if style == "Ring" and (mode == "Wall" or mode == "Floor" or mode == "AtoB") then
		mode = "Random"
	end

	local isSingleUseAlly = false

	if mode == "GoToAlly" and targetPlayer and targetPlayer.Character then
		local tHrp = targetPlayer.Character:FindFirstChild("HumanoidRootPart")
		if tHrp then
			portalPosB = tHrp.Position + Vector3.new(0, 1, 0)
			isSingleUseAlly = true
		end
	elseif mode == "BringAlly" and targetPlayer and targetPlayer.Character then
		local tHrp = targetPlayer.Character:FindFirstChild("HumanoidRootPart")
		if tHrp then
			portalPosA = tHrp.Position + (tHrp.CFrame.LookVector * 5)
			portalPosB = hrp.Position + Vector3.new(0, 1, 0)
			isSingleUseAlly = true
		end
	elseif mode == "Wall" and mousePos and mouseTarget then
		local oppPos, oppNormal = getWallOppositeSide(hrp.Position, mousePos, mouseTarget)
		if oppPos then
			-- Los alejamos 1.5 studs de la normal para evitar quedarse dentro
			portalPosA = mousePos + ((hrp.Position - mousePos).Unit * 1.5)
			portalPosB = oppPos + (oppNormal * 1.5)
		else
			mode = "Floor"
		end
	end

	if mode == "Floor" or mode == "AtoB" then
		if mousePos then
			portalPosB = mousePos + Vector3.new(0, 3.5, 0)
		else
			mode = "Random"
		end
	end

	if mode == "Auto" then
		if mouseTarget and mouseTarget.Parent and mouseTarget.Parent:FindFirstChild("Humanoid") then
			local tp = Players:GetPlayerFromCharacter(mouseTarget.Parent)
			if tp and not mouseTarget.Parent:HasTag("exe") then
				local tHrp = mouseTarget.Parent:FindFirstChild("HumanoidRootPart")
				if tHrp then
					portalPosB = tHrp.Position + Vector3.new(0, 1, 0)
					isSingleUseAlly = true
				end
			end
		elseif mouseTarget and mouseTarget:IsA("BasePart") then
			local oppPos, oppNormal = getWallOppositeSide(hrp.Position, mousePos, mouseTarget)
			if oppPos and style == "Portal" then
				portalPosA = mousePos + ((hrp.Position - mousePos).Unit * 1.5)
				portalPosB = oppPos + (oppNormal * 1.5)
			elseif style == "Portal" then
				portalPosB = mousePos + Vector3.new(0, 3.5, 0)
			else
				mode = "Random"
			end
		else
			mode = "Random"
		end
	end

	if mode == "Random" and not portalPosB then
		local spawns = {}
		local currentMap = workspace:FindFirstChild("game") and workspace.game:FindFirstChild("currentMap")
		if currentMap then
			for _, obj in ipairs(currentMap:GetDescendants()) do
				if obj:IsA("BasePart") and obj.Parent then
					local pName = obj.Parent.Name
					if pName == "side1" or pName == "side2" or pName == "spawns" or pName == "dullSpawns" or pName == "dullExeSpawns" then
						table.insert(spawns, obj.Position)
					end
				end
			end
		end

		if #spawns > 0 then
			for i = 1, 10 do
				local candidate = spawns[math.random(1, #spawns)]
				local safePos = getSafeRingPosition(candidate)
				if safePos then
					portalPosB = safePos
					break
				end
			end
			if not portalPosB then
				portalPosB = spawns[math.random(1, #spawns)] + Vector3.new(0, 5.5, 0)
			end
		else
			portalPosB = hrp.Position + Vector3.new(0, 50, 0)
		end
	end

	if style == "Ring" then
		local safeA = getSafeRingPosition(portalPosA)
		local safeB = getSafeRingPosition(portalPosB)
		if safeA then portalPosA = safeA end
		if safeB then portalPosB = safeB end

		char:SetAttribute("PortalCooldown", true)
		task.delay(1.5, function() if char then char:SetAttribute("PortalCooldown", nil) end end)
	end

	local function createVisualArrivalRing(pos)
		local efectosFolder = ReplicatedStorage:FindFirstChild("Efectos nuevos de TD")
		local ringAsset = efectosFolder and efectosFolder:FindFirstChild("Amy Ring Portal")
		if ringAsset then
			local fRing = ringAsset:Clone()
			local origRot = fRing:IsA("Model") and fRing:GetPivot().Rotation or fRing.CFrame.Rotation
			local finalCF = CFrame.new(pos) * origRot

			if fRing:IsA("Model") then fRing:PivotTo(finalCF) else fRing.CFrame = finalCF end

			for _, part in ipairs(fRing:GetDescendants()) do
				if part:IsA("BasePart") then
					part.Anchored = true
					part.CanCollide = false
					part.CanTouch = false
					part.CanQuery = false
				end
			end
			if fRing:IsA("BasePart") then
				fRing.Anchored = true
				fRing.CanCollide = false
				fRing.CanTouch = false
				fRing.CanQuery = false
			end

			fRing.Parent = workspace

			local sfx = fRing:FindFirstChild("ringTeleportation", true)
			if sfx and sfx:IsA("Sound") then
				linkSoundToGroup(sfx)
				sfx:Play()
			end
			Debris:AddItem(fRing, 1.5)
		end
	end

	local function createPortalNode(pos)
		local pNode
		local origRot = CFrame.Angles(0, 0, 0)

		if style == "Ring" then
			local efectosFolder = ReplicatedStorage:FindFirstChild("Efectos nuevos de TD")
			local ringAsset = efectosFolder and efectosFolder:FindFirstChild("Amy Ring Portal")
			if ringAsset then
				pNode = ringAsset:Clone()
				origRot = pNode:IsA("Model") and pNode:GetPivot().Rotation or pNode.CFrame.Rotation

				local sfx = pNode:FindFirstChild("ringAppearance", true)
				if sfx and sfx:IsA("Sound") then
					linkSoundToGroup(sfx)
					sfx.Volume = 8
					sfx:Play()
				else
					local fallbackSfx = Instance.new("Sound", pNode.PrimaryPart or pNode)
					fallbackSfx.SoundId = "rbxassetid://73568035796901"
					fallbackSfx.Volume = 8
					linkSoundToGroup(fallbackSfx)
					fallbackSfx:Play()
				end
			else
				pNode = Instance.new("Part")
				pNode.Size = Vector3.new(8, 8, 1)
				pNode.Color = Color3.fromRGB(255, 200, 0)
				pNode.Material = Enum.Material.Neon
			end
		else
			local efectosFolder = ReplicatedStorage:FindFirstChild("Efectos nuevos de TD")
			local portalEffect = efectosFolder and efectosFolder:FindFirstChild("Chaos control Portal")
			if portalEffect then
				if portalEffect:IsA("Model") or portalEffect:IsA("BasePart") then
					pNode = portalEffect:Clone()
					origRot = pNode:IsA("Model") and pNode:GetPivot().Rotation or pNode.CFrame.Rotation
				else
					pNode = Instance.new("Part")
					pNode.Size = Vector3.new(1,1,1); pNode.Transparency = 1
					local eff = portalEffect:Clone(); eff.Parent = pNode
				end
			else
				pNode = Instance.new("Part")
				pNode.Size = Vector3.new(6, 8, 0.5)
				pNode.Color = Color3.fromRGB(150, 0, 255)
				pNode.Material = Enum.Material.Neon
			end

			local sfx = Instance.new("Sound", pNode)
			sfx.SoundId = "rbxassetid://9064077163"
			sfx.Volume = 8
			linkSoundToGroup(sfx)
			sfx:Play()
		end

		if pNode:IsA("BasePart") then
			pNode.Anchored = true
			pNode.CanCollide = false
		end

		pNode:AddTag("ChaosPortal")

		local dirToAmy = hrp.Position - pos
		local flatDir = Vector3.new(dirToAmy.X, 0, dirToAmy.Z)
		local baseCF = CFrame.new(pos)
		if flatDir.Magnitude > 0.001 then
			baseCF = CFrame.lookAt(pos, pos + flatDir.Unit)
		end

		local finalCFrame = baseCF * origRot
		if pNode:IsA("Model") then pNode:PivotTo(finalCFrame) else pNode.CFrame = finalCFrame end

		local hitbox = Instance.new("Part")
		hitbox.Name = "Hitbox"
		hitbox.Size = style == "Ring" and Vector3.new(8, 8, 4) or Vector3.new(7, 9, 4)
		hitbox.CFrame = CFrame.new(pos)
		hitbox.Transparency = 1
		hitbox.CanCollide = false
		hitbox.Anchored = true
		hitbox.Parent = pNode

		local prompt = nil
		if style == "Portal" then
			prompt = Instance.new("ProximityPrompt")
			prompt.ActionText = "Enter Portal"
			prompt.ObjectText = "Chaos Space"
			prompt.KeyboardKeyCode = Enum.KeyCode.E
			prompt.HoldDuration = 0
			prompt.RequiresLineOfSight = false
			prompt.MaxActivationDistance = 8
			prompt.Style = Enum.ProximityPromptStyle.Default
			prompt.Parent = hitbox
		end

		pNode.Parent = workspace
		return pNode, hitbox, prompt
	end

	if style == "Ring" and isSingleUseAlly then
		local portalA, hitA = createPortalNode(portalPosA)
		if portalA then
			Debris:AddItem(portalA, PORTAL_DURATION)
			hitA.Touched:Connect(function(hit)
				local hitChar = hit.Parent
				if hitChar and hitChar:FindFirstChild("HumanoidRootPart") then
					if hitChar:GetAttribute("PortalCooldown") then return end

					if hitChar:HasTag("exe") or hitChar:HasTag("minion") or hitChar:HasTag("decoy") or (not hitChar:HasTag("exe") and not hitChar:HasTag("minion")) then
						hitChar:SetAttribute("PortalCooldown", true)
						task.delay(1.5, function() if hitChar then hitChar:SetAttribute("PortalCooldown", nil) end end)

						local isExe = hitChar:HasTag("exe") or hitChar:HasTag("decoy")
						local destPos = portalPosB + Vector3.new(0, 5.5, 0)

						hitChar.HumanoidRootPart.CFrame = CFrame.new(destPos)
						createVisualArrivalRing(destPos)
						portalA:Destroy()

						if isExe then
							local dist = (portalPosA - destPos).Magnitude
							local stunTime = math.clamp(dist / 15, 1.5, 8.0) 
							local exePlayer = Players:GetPlayerFromCharacter(hitChar)

							local kbInfo = {
								vector = hitChar.HumanoidRootPart.CFrame.LookVector * -35,
								duration = 0.5,
								power = Vector3.new(20000, 0, 20000)
							}

							if exePlayer then
								stunning.ApplyStun(exePlayer, stunTime, char, kbInfo, "AdminChaos") -- [EXE-IFRAME V2] atraviesa iframes 
								soundEffects.playSound(exePlayer, "stun")
							elseif hitChar:HasTag("decoy") then
								stunning.ApplyStun(hitChar, stunTime, char, kbInfo)
							end
						end
					end
				end
			end)
		end
	else
		local portalA, hitA, promptA = createPortalNode(portalPosA)
		local portalB, hitB, promptB = createPortalNode(portalPosB)

		if portalA and portalB then
			local function setupTeleport(pFrom, hitFrom, promptFrom, pTo)
				local function teleportEntity(entityChar, isExe)
					if entityChar:GetAttribute("PortalCooldown") then return end
					entityChar:SetAttribute("PortalCooldown", true)
					task.delay(1.5, function() if entityChar then entityChar:SetAttribute("PortalCooldown", nil) end end)

					local root = entityChar:FindFirstChild("HumanoidRootPart")
					if root then
						local destCF = pTo:IsA("Model") and pTo:GetPivot() or pTo.CFrame

						if style == "Portal" then
							local sfx = Instance.new("Sound", root)
							sfx.SoundId = "rbxassetid://9064077163"
							sfx.Volume = 8
							linkSoundToGroup(sfx)
							sfx:Play()
							Debris:AddItem(sfx, 2)
						elseif style == "Ring" then
							createVisualArrivalRing(destCF.Position)
						end

						root.CFrame = destCF

						if isExe then
							local sourceCF = pFrom:IsA("Model") and pFrom:GetPivot() or pFrom.CFrame
							local dist = (sourceCF.Position - destCF.Position).Magnitude
							local stunTime = math.clamp(dist / 15, 1.5, 8.0) 
							local exePlayer = Players:GetPlayerFromCharacter(entityChar)

							local kbInfo = {
								vector = root.CFrame.LookVector * -35,
								duration = 0.5,
								power = Vector3.new(20000, 0, 20000)
							}

							if exePlayer then
								stunning.ApplyStun(exePlayer, stunTime, char, kbInfo, "AdminChaos") -- [EXE-IFRAME V2] atraviesa iframes 
								soundEffects.playSound(exePlayer, "stun")
							elseif entityChar:HasTag("decoy") then
								stunning.ApplyStun(entityChar, stunTime, char, kbInfo)
							end

							if portalA then portalA:Destroy() end
							if portalB then portalB:Destroy() end
						elseif isSingleUseAlly then
							if portalA then portalA:Destroy() end
							if portalB then portalB:Destroy() end
						end
					end
				end

				if style == "Portal" and promptFrom then
					promptFrom.Triggered:Connect(function(plr)
						local pChar = plr.Character
						if pChar and not pChar:HasTag("exe") and not pChar:HasTag("minion") then
							teleportEntity(pChar, false)
						end
					end)
				end

				hitFrom.Touched:Connect(function(hit)
					local hitChar = hit.Parent
					if hitChar and hitChar:FindFirstChild("HumanoidRootPart") then
						if style == "Ring" then
							local isExe = hitChar:HasTag("exe") or hitChar:HasTag("minion") or hitChar:HasTag("decoy")
							teleportEntity(hitChar, isExe)
						else
							if hitChar:HasTag("exe") or hitChar:HasTag("minion") or hitChar:HasTag("decoy") then
								teleportEntity(hitChar, true)
							end
						end
					end
				end)
			end

			setupTeleport(portalA, hitA, promptA, portalB)
			setupTeleport(portalB, hitB, promptB, portalA)

			Debris:AddItem(portalA, PORTAL_DURATION)
			Debris:AddItem(portalB, PORTAL_DURATION)
		end
	end
end)