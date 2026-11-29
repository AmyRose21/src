-- [FILE: ServerScriptService/game/thiefHelpers.luau]
local helpers = {}

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Debris = game:GetService("Debris")
local CollectionService = game:GetService("CollectionService")
local ServerScriptService = game:GetService("ServerScriptService")

local serverGameFolder = ServerScriptService:FindFirstChild("game")
local stunning = require(serverGameFolder:FindFirstChild("stunning"))
local guiModule = require(serverGameFolder:FindFirstChild("gui"))

function helpers.playGlobalSound(parentPart: BasePart?, soundId: string, volume: number, rollMin: number?, rollMax: number?, customName: string?, speed: number?)
	if not parentPart then return end
	local sfx = Instance.new("Sound")
	sfx.Name = customName or "SpellThiefSfx"
	sfx.SoundId = soundId
	sfx.Volume = volume or 2
	sfx.RollOffMode = Enum.RollOffMode.Inverse
	sfx.RollOffMinDistance = rollMin or 15
	sfx.RollOffMaxDistance = rollMax or 10000
	sfx.PlaybackSpeed = speed or 1

	local sfxGroup = game:GetService("SoundService"):FindFirstChild("soundEffects")
	if sfxGroup then
		sfx.SoundGroup = sfxGroup
	end

	sfx.Parent = parentPart
	sfx:Play()
	local duration = (sfx.TimeLength > 0 and sfx.TimeLength or 4) / sfx.PlaybackSpeed
	Debris:AddItem(sfx, duration + 1)
end

function helpers.getOrEquipCannon(character: Model)
	local arm1 = character:FindFirstChild("arm1")
	if not arm1 then return nil end

	local cannon = arm1:FindFirstChild("armCannon")
	if not cannon then
		local dummy = game:GetService("ServerStorage"):FindFirstChild("characters") and game:GetService("ServerStorage").characters:FindFirstChild("tails")
		if dummy and dummy:FindFirstChild("arm1") and dummy.arm1:FindFirstChild("armCannon") then
			cannon = dummy.arm1.armCannon:Clone()
			cannon.Parent = arm1

			local playerHand = arm1:FindFirstChild("hand") and arm1.hand:FindFirstChild("hand")
			local dummyHand = dummy.arm1:FindFirstChild("hand") and dummy.arm1.hand:FindFirstChild("hand")
			local cannonMain = cannon:FindFirstChild("cannonMain")
			local dummyCannonMain = dummy.arm1.armCannon:FindFirstChild("cannonMain")

			if playerHand and dummyHand and cannonMain and dummyCannonMain then
				local offset = dummyHand.CFrame:ToObjectSpace(dummyCannonMain.CFrame)
				local weld = Instance.new("Motor6D")
				weld.Name = "ThiefCannonWeld"
				weld.Part0 = playerHand
				weld.Part1 = cannonMain
				weld.C0 = offset
				weld.C1 = CFrame.new()
				weld.Parent = playerHand
			end

			for _, part in ipairs(cannon:GetDescendants()) do
				if part:IsA("BasePart") then
					part.Anchored = false
					part.Massless = true
					part.CanCollide = false
				end
			end
		end
	end
	return cannon
end

function helpers.setCannonVisibility(cannon: Instance?, visible: boolean)
	if not cannon then return end
	for _, part in ipairs(cannon:GetDescendants()) do
		if part:IsA("BasePart") or part:IsA("MeshPart") or part:IsA("Decal") then
			if not part:GetAttribute("OrigTrans") then
				part:SetAttribute("OrigTrans", part.Transparency)
			end
			part.Transparency = visible and part:GetAttribute("OrigTrans") or 1
		end
	end
end

-- [REEMPLAZA ESTAS DOS FUNCIONES EN TU ARCHIVO DE THIEFHELPERS.LUAU]

function helpers.pullTargetToThief(thiefCharacter: Model, targetCharacter: Model)
	local thiefRoot = thiefCharacter:FindFirstChild("HumanoidRootPart")
	local targetRoot = targetCharacter:FindFirstChild("HumanoidRootPart")
	local thiefHumanoid = thiefCharacter:FindFirstChildOfClass("Humanoid")
	if not thiefRoot or not targetRoot or not thiefHumanoid then return end
	local targetPlayer = Players:GetPlayerFromCharacter(targetCharacter)
	local thiefPlayer = Players:GetPlayerFromCharacter(thiefCharacter)

	local PULL_SPEED = 75
	local MAX_DURATION = 2
	local STOP_PULLING_DISTANCE = 2.5
	local startTime = tick()
	local connection = nil

	-- Sincronización de estados para la réplica de físicas del cliente
	local displayPlayers = game:GetService("ReplicatedStorage"):FindFirstChild("displayPlayers")
	local thiefDisplayer = thiefPlayer and displayPlayers:FindFirstChild(thiefPlayer.Name)
	local targetDisplayer = targetPlayer and displayPlayers:FindFirstChild(targetPlayer.Name)

	local grapplingVal, grappledVal
	if thiefDisplayer and targetDisplayer then
		grapplingVal = Instance.new("StringValue")
		grapplingVal.Name = "grappling"
		grapplingVal.Value = tostring(targetCharacter.Name)
		grapplingVal.Parent = thiefDisplayer

		grappledVal = Instance.new("BoolValue")
		grappledVal.Name = "grappled"
		grappledVal.Value = true
		grappledVal.Parent = targetDisplayer
	end

	local function cleanup()
		if connection then connection:Disconnect() connection = nil end
		if targetRoot and targetRoot.Parent then
			targetRoot.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
		end
		if grapplingVal then grapplingVal:Destroy() end
		if grappledVal then grappledVal:Destroy() end
		if targetPlayer then guiModule.changePlayerStats(targetPlayer, { stunned = false }) end
		helpers.playGlobalSound(thiefRoot, "rbxassetid://9113592461", 1, 10, 10000, "Thief_GrappleBroken", 1)
	end

	if targetPlayer then guiModule.changePlayerStats(targetPlayer, { stunned = true }) end
	connection = RunService.Heartbeat:Connect(function()
		if not thiefRoot or not thiefRoot.Parent or not targetRoot or not targetRoot.Parent then
			cleanup()
			return
		end
		local directionToThief = (thiefRoot.Position - targetRoot.Position)
		local distance = directionToThief.Magnitude
		if distance <= STOP_PULLING_DISTANCE or (tick() - startTime) >= MAX_DURATION then
			cleanup()
			return
		end
		if distance > 0.01 then
			local velocityVector = directionToThief.Unit * PULL_SPEED
			local yVelocity = velocityVector.Y < 0 and velocityVector.Y or math.min(velocityVector.Y, 0)
			targetRoot.AssemblyLinearVelocity = Vector3.new(velocityVector.X, yVelocity, velocityVector.Z)
		else
			targetRoot.AssemblyLinearVelocity = Vector3.zero
		end
		if targetPlayer then guiModule.changePlayerStats(targetPlayer, { stunned = true }) end
	end)
end

function helpers.pullThiefToTarget(thiefCharacter: Model, targetCharacter: Model)
	local thiefRoot = thiefCharacter:FindFirstChild("HumanoidRootPart")
	local targetRoot = targetCharacter:FindFirstChild("HumanoidRootPart")
	if not thiefRoot or not targetRoot then return end
	local targetPlayer = Players:GetPlayerFromCharacter(targetCharacter)
	local thiefPlayer = Players:GetPlayerFromCharacter(thiefCharacter)

	local PULL_SPEED = 75
	local MAX_DURATION = 2
	local STOP_PULLING_DISTANCE = 2.5
	local startTime = tick()
	local connection = nil

	-- Sincronización de estados para la réplica de físicas del cliente
	local displayPlayers = game:GetService("ReplicatedStorage"):FindFirstChild("displayPlayers")
	local thiefDisplayer = thiefPlayer and displayPlayers:FindFirstChild(thiefPlayer.Name)
	local targetDisplayer = targetPlayer and displayPlayers:FindFirstChild(targetPlayer.Name)

	local grapplingVal, grappledVal
	if thiefDisplayer and targetDisplayer then
		grapplingVal = Instance.new("StringValue")
		grapplingVal.Name = "grappling"
		grapplingVal.Value = tostring(thiefCharacter.Name)
		grapplingVal.Parent = targetDisplayer

		grappledVal = Instance.new("BoolValue")
		grappledVal.Name = "grappled"
		grappledVal.Value = true
		grappledVal.Parent = thiefDisplayer
	end

	local function cleanup()
		if connection then connection:Disconnect() connection = nil end
		if thiefRoot and thiefRoot.Parent then
			thiefRoot.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
		end
		if grapplingVal then grapplingVal:Destroy() end
		if grappledVal then grappledVal:Destroy() end
		if targetCharacter:HasTag("stunned") then targetCharacter:RemoveTag("stunned") end
		if thiefPlayer then guiModule.changePlayerStats(thiefPlayer, { stunned = false }) end
		if targetPlayer then guiModule.changePlayerStats(targetPlayer, { stunned = false }) end
		helpers.playGlobalSound(thiefRoot, "rbxassetid://9113592461", 1, 10, 10000, "Thief_GrappleBroken", 1)
	end

	if not targetCharacter:HasTag("stunned") then targetCharacter:AddTag("stunned") end
	if thiefPlayer then guiModule.changePlayerStats(thiefPlayer, { stunned = true }) end
	if targetPlayer then guiModule.changePlayerStats(targetPlayer, { stunned = true }) end
	connection = RunService.Heartbeat:Connect(function()
		if not thiefRoot or not thiefRoot.Parent or not targetRoot or not targetRoot.Parent then
			cleanup()
			return
		end
		local directionToTarget = (targetRoot.Position - thiefRoot.Position)
		local distance = directionToTarget.Magnitude
		if distance <= STOP_PULLING_DISTANCE or (tick() - startTime) >= MAX_DURATION then
			cleanup()
			return
		end
		if distance > 0.01 then
			local velocityVector = directionToTarget.Unit * PULL_SPEED
			local yVelocity = math.min(velocityVector.Y, 0)
			thiefRoot.AssemblyLinearVelocity = Vector3.new(velocityVector.X, yVelocity, velocityVector.Z)
		else
			thiefRoot.AssemblyLinearVelocity = Vector3.zero
		end
	end)
end

local activeWheeee = {}
function helpers.triggerWheeeeePassive(player: Player, character: Model)
	-- >>> DESACTIVACIÓN TEMPORAL DE LA PASIVA <<<
	-- Al regresar inmediatamente, la habilidad es ignorada por completo pero 
	-- el código sigue existiendo por si deseas habilitarla de nuevo en el futuro.
	if true then return end 

	local root = character:FindFirstChild("HumanoidRootPart")
	if not root then return end

	if activeWheeee[character] then
		activeWheeee[character].cancel()
	end

	local currentWalk = player.PlayerGui.stats:GetAttribute("walkingSpeed") or 16
	local currentRun = player.PlayerGui.stats:GetAttribute("runningSpeed") or 30

	guiModule.changePlayerStats(player, { walkingSpeed = currentWalk + 10, runningSpeed = currentRun + 18 })
	task.delay(3, function()
		if player and player.Parent then 
			guiModule.changePlayerStats(player, { walkingSpeed = currentWalk, runningSpeed = currentRun }) 
		end
	end)

	local bolts = {}
	for i = 1, 3 do
		local bolt = Instance.new("Part")
		bolt.Shape = Enum.PartType.Ball
		bolt.Size = Vector3.new(1.2, 1.2, 1.2)
		bolt.Material = Enum.Material.Neon
		bolt.Color = Color3.fromRGB(255, 105, 180)
		bolt.CanCollide = false
		bolt.Anchored = true
		bolt.CFrame = root.CFrame
		bolt.Parent = workspace

		local trail = Instance.new("Trail", bolt)
		local att0 = Instance.new("Attachment", bolt); att0.Position = Vector3.new(0, 0.6, 0)
		local att1 = Instance.new("Attachment", bolt); att1.Position = Vector3.new(0, -0.6, 0)
		trail.Attachment0 = att0; trail.Attachment1 = att1
		trail.Color = ColorSequence.new(Color3.fromRGB(255, 105, 180))
		trail.Lifetime = 0.3

		table.insert(bolts, {part = bolt, angle = (i * (math.pi * 2) / 3), fired = false, target = nil})
	end

	local startTime = tick()
	local activationTime = startTime + 1.5
	local lastFireTime = 0
	local FIRE_DELAY = 0.35
	local orbitConn

	local function cleanUp()
		if orbitConn then orbitConn:Disconnect() end
		for _, b in ipairs(bolts) do
			if b.part then b.part:Destroy() end
		end
		if activeWheeee[character] and activeWheeee[character].conn == orbitConn then
			activeWheeee[character] = nil
		end
	end

	activeWheeee[character] = { cancel = cleanUp, conn = nil }

	orbitConn = RunService.Heartbeat:Connect(function(dt)
		if not character or not character.Parent or not root.Parent then
			cleanUp()
			return
		end

		local currentTime = tick()
		local elapsed = currentTime - startTime
		if elapsed > 10 then
			cleanUp()
			return
		end

		local targetExe = nil
		if currentTime >= activationTime then
			for _, exe in ipairs(CollectionService:GetTagged("exe")) do
				if exe:FindFirstChild("HumanoidRootPart") and not exe:HasTag("dead") and not exe:HasTag("stunned") then
					if (exe.HumanoidRootPart.Position - root.Position).Magnitude <= 35 then
						targetExe = exe
						break
					end
				end
			end
		end

		local allFiredAndDestroyed = true
		for _, b in ipairs(bolts) do
			if not b.part or not b.part.Parent then continue end
			allFiredAndDestroyed = false

			if not b.fired then
				if targetExe and (currentTime - lastFireTime >= FIRE_DELAY) then
					b.fired = true
					b.target = targetExe
					lastFireTime = currentTime

					b.part.Anchored = false
					local lv = Instance.new("LinearVelocity")
					lv.Attachment0 = b.part:FindFirstChildOfClass("Attachment") or Instance.new("Attachment", b.part)
					lv.MaxAxesForce = Vector3.new(100000, 100000, 100000)
					local dir = (targetExe.HumanoidRootPart.Position - b.part.Position).Unit
					lv.VectorVelocity = dir * 120
					lv.Parent = b.part

					b.part.Touched:Connect(function(hit)
						if hit:IsDescendantOf(b.target) then
							b.part:Destroy()
							if not b.target:HasTag("stunned") then
								local exePlayer = Players:GetPlayerFromCharacter(b.target)
								if exePlayer then stunning.ApplyStun(exePlayer, 0.8, character) end
							end
						end
					end)
					Debris:AddItem(b.part, 1.5)
				else
					b.angle = b.angle + math.rad(6)
					local x = math.cos(b.angle) * 5
					local y = math.sin(elapsed * 4) * 2
					local z = math.sin(b.angle) * 5
					b.part.CFrame = root.CFrame * CFrame.new(x, y, z)
				end
			else
				if b.target and b.target.Parent and b.target:FindFirstChild("HumanoidRootPart") then
					local exeRoot = b.target.HumanoidRootPart
					local dist = (b.part.Position - exeRoot.Position).Magnitude
					if dist <= 4.5 then
						b.part:Destroy()
						if not b.target:HasTag("stunned") then
							local exePlayer = Players:GetPlayerFromCharacter(b.target)
							if exePlayer then stunning.ApplyStun(exePlayer, 0.8, character) end
						end
					end
				end
			end
		end

		if allFiredAndDestroyed then cleanUp() end
	end)
end

return helpers