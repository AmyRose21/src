local metalsonic = {}
local Debris = game:GetService("Debris")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local ServerStorage = game:GetService("ServerStorage")
local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService") -- [V22 CLON]
local displayPlayers = ReplicatedStorage:WaitForChild("displayPlayers")
local serverGameFolder = ServerScriptService:FindFirstChild("game")
local assetsFolder = ServerStorage:FindFirstChild("assets")
local modules = ServerScriptService:FindFirstChild("modules")
local isStudio = RunService:IsStudio()
local guiModule = require(serverGameFolder:FindFirstChild("gui"))
local revives = require(serverGameFolder:FindFirstChild("revives"))
local stunning = require(serverGameFolder:FindFirstChild("stunning"))
local replication = require(serverGameFolder:FindFirstChild("replication"))
local soundEffects = require(serverGameFolder:FindFirstChild("soundEffects"))
local cooldowns = require(modules.cooldowns)
local METAL_EXPLODE_STUN_DURATION = 6
local METAL_EXPLODE_KNOCKBACK_STRENGTH = 65
local cooldownNames = { 20, 3, 27 }
local doFullCooldown = {}
local doingPush = {}
local activeWelds = {}
local processingGrapple = {} -- Anti-Multi Hook

local function cleanupPushWeld(pusherCharacter, weldData)
	local pushMotor = weldData.weld
	if not pushMotor or not pushMotor.Parent then
		return
	end

	local targetCharacter = weldData.target
	local pushingValue = weldData.pushingValue
	local pushedValue = weldData.pushedValue
	local targetPlayer = Players:GetPlayerFromCharacter(targetCharacter)
	local targetRoot = targetCharacter:FindFirstChild("HumanoidRootPart")
	local targetHumanoid = targetCharacter:FindFirstChild("Humanoid")

	for _, part in ipairs(targetCharacter:GetChildren()) do
		if part:IsA("Part") or part:IsA("BasePart") then
			part.Massless = false
		end
	end

	if targetRoot and targetRoot.Parent then
		targetRoot.CanQuery = true
		targetRoot.CanTouch = true
		if not targetRoot.Anchored then
			targetRoot.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
			targetRoot.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
		end
	end

	if targetCharacter:HasTag("stunned") then
		targetCharacter:RemoveTag("stunned")
	end

	if pusherCharacter:HasTag("iframes") then
		pusherCharacter:RemoveTag("invincibility")
		pusherCharacter:RemoveTag("iframes")
	end

	if targetPlayer then
		guiModule.changePlayerStats(targetPlayer, { stunned = false })
	end

	if activeWelds[pusherCharacter] then
		for i, data in ipairs(activeWelds[pusherCharacter]) do
			if data.weld == pushMotor then
				table.remove(activeWelds[pusherCharacter], i)
				break
			end
		end
		if #activeWelds[pusherCharacter] == 0 then
			activeWelds[pusherCharacter] = nil
		end
	end

	if pushMotor and pushMotor.Parent then
		pushMotor:Destroy()
	end
	if pushingValue and pushingValue.Parent then
		pushingValue:Destroy()
	end
	if pushedValue and pushedValue.Parent then
		pushedValue:Destroy()
	end

	if targetCharacter:HasTag("exe") and targetRoot then
		local rayParams = RaycastParams.new()
		rayParams.FilterDescendantsInstances = { targetCharacter }
		rayParams.FilterType = Enum.RaycastFilterType.Blacklist
		local attachment0 = Instance.new("Attachment")
		attachment0.Parent = targetRoot
		local worldAttachment = Instance.new("Attachment")
		worldAttachment.Parent = workspace.Terrain
		worldAttachment.WorldPosition = targetRoot.Position
		local alignOri = Instance.new("AlignOrientation")
		alignOri.Attachment0 = attachment0
		alignOri.Attachment1 = worldAttachment
		alignOri.RigidityEnabled = true
		alignOri.MaxTorque = math.huge
		alignOri.Parent = targetRoot

		local result = workspace:Raycast(targetRoot.Position, Vector3.new(0, -10, 0), rayParams)
		if result then
			local groundY = result.Position.Y
			local heightOffset = targetHumanoid and targetHumanoid.HipHeight or 2
			targetRoot.CFrame = CFrame.new(result.Position + Vector3.new(0, heightOffset, 0), result.Position + Vector3.new(0, heightOffset, 0) + targetRoot.CFrame.LookVector)
		end

		task.delay(0.35, function()
			alignOri:Destroy()
			attachment0:Destroy()
			worldAttachment:Destroy()
		end)

		if targetHumanoid then
			targetHumanoid.PlatformStand = false
			targetHumanoid:ChangeState(Enum.HumanoidStateType.Running)
		end
	end

	if targetPlayer then
		-- APLICAR STUN AL SOLTAR (SIN DAÑO)
		stunning.ApplyStun(targetPlayer, 1.25, pusherCharacter, nil)
	end
end

local function pullTargetToPlayer(playerCharacter: any, targetCharacter: any): ()
	local playerRoot = playerCharacter:FindFirstChild("HumanoidRootPart")
	local targetRoot = targetCharacter:FindFirstChild("HumanoidRootPart")
	local playerHumanoid = playerCharacter:FindFirstChildOfClass("Humanoid")
	if not playerRoot or not targetRoot or not playerHumanoid then
		return
	end
	local targetPlayer = Players:GetPlayerFromCharacter(targetCharacter)
	local playerDisplayer = playerCharacter and displayPlayers:FindFirstChild(playerCharacter.Name)
	-- [V22 CLON] Si Metal engancha al señuelo (decoy), se lo lleva de verdad:
	-- se le marca como aturdido para que su IA suelte el avance y reaccione
	-- como un jugador enganchado (anim de stun) mientras es arrastrado.
	local pulledDecoy = targetCharacter:HasTag("decoy")
	if pulledDecoy and not targetCharacter:HasTag("stunned") then
		targetCharacter:AddTag("stunned")
	end
	local targetDisplayPlayer = targetPlayer and displayPlayers:FindFirstChild(targetPlayer.Name)
	local grappling = Instance.new("StringValue")
	grappling.Name = "grappling"
	grappling.Value = tostring(targetCharacter.Name)
	grappling.Parent = playerDisplayer
	local grappledValue = Instance.new("BoolValue")
	grappledValue.Name = "grappled"
	grappledValue.Value = true
	grappledValue.Parent = targetDisplayPlayer
	local PULL_SPEED = 75
	local MAX_DURATION = 2
	local STOP_PULLING_DISTANCE = 2.5
	local startTime = tick()
	local connection: RBXScriptConnection?

	local function cleanup()
		if connection then
			connection:Disconnect()
			connection = nil
		end
		if grappledValue and grappledValue.Parent then
			grappledValue:Destroy()
		end
		if grappling and grappling.Parent then
			grappling:Destroy()
		end
		if targetRoot and targetRoot.Parent then
			targetRoot.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
		end
		-- [V22 CLON] liberar al señuelo del estado de agarre
		if pulledDecoy and targetCharacter and targetCharacter.Parent and targetCharacter:HasTag("stunned") then
			targetCharacter:RemoveTag("stunned")
		end
	end

	guiModule.changePlayerStats(targetPlayer, {
		stunned = true
	})

	connection = RunService.Heartbeat:Connect(function(deltaTime)
		if not playerRoot or not playerRoot.Parent or
			not targetRoot or not targetRoot.Parent or
			not playerHumanoid or not playerHumanoid.Parent then
			cleanup()
			return
		end
		local currentTargetPosition = targetRoot.Position
		local currentPlayerPosition = playerRoot.Position
		local directionToPlayer = (currentPlayerPosition - currentTargetPosition)
		local distance = directionToPlayer.Magnitude

		if distance <= STOP_PULLING_DISTANCE or (tick() - startTime) >= MAX_DURATION then
			cleanup()
			guiModule.changePlayerStats(targetPlayer, {
				stunned = false
			})
			return
		end

		if distance > 0.01 then
			local velocityVector = directionToPlayer.Unit * PULL_SPEED
			local yVelocity = velocityVector.Y < 0 and velocityVector.Y or math.min(velocityVector.Y, 0)
			targetRoot.AssemblyLinearVelocity = Vector3.new(velocityVector.X, yVelocity, velocityVector.Z)
		else
			targetRoot.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
		end
		guiModule.changePlayerStats(targetPlayer, {
			stunned = true
		})
	end)
end

local function pullPlayerToTarget(playerCharacter: any, targetCharacter: any): ()
	local playerRoot = playerCharacter:FindFirstChild("HumanoidRootPart")
	local targetRoot = targetCharacter:FindFirstChild("HumanoidRootPart")
	local playerHumanoid = playerCharacter:FindFirstChildOfClass("Humanoid")
	if not playerRoot or not targetRoot or not playerHumanoid then
		return
	end
	local targetPlayer = Players:GetPlayerFromCharacter(targetCharacter)
	local playerPlayer = Players:GetPlayerFromCharacter(playerCharacter)
	local targetDisplayer = targetCharacter and displayPlayers:FindFirstChild(targetCharacter.Name)
	local playerDisplayPlayer = playerPlayer and displayPlayers:FindFirstChild(playerPlayer.Name)

	local grappledValue = Instance.new("BoolValue")
	grappledValue.Name = "grappled"
	grappledValue.Value = true
	grappledValue.Parent = playerDisplayPlayer

	local grapplingValue = Instance.new("BoolValue")
	grapplingValue.Name = "grappling"
	grapplingValue.Value = true
	grapplingValue.Parent = targetDisplayer

	local PULL_SPEED = 75
	local MAX_DURATION = 2
	local STOP_PULLING_DISTANCE = 2.5
	local startTime = tick()
	local connection: RBXScriptConnection?

	local function cleanup()
		if connection then
			connection:Disconnect()
			connection = nil
		end
		if grappledValue and grappledValue.Parent then
			grappledValue:Destroy()
		end
		if playerRoot and playerRoot.Parent then
			playerRoot.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
		end
	end

	if not targetCharacter:HasTag("stunned") then
		targetCharacter:AddTag("stunned")
	end

	guiModule.changePlayerStats(playerPlayer, {
		stunned = true
	})
	guiModule.changePlayerStats(targetPlayer, {
		stunned = true
	})

	connection = RunService.Heartbeat:Connect(function(deltaTime)
		if not playerRoot or not playerRoot.Parent or
			not targetRoot or not targetRoot.Parent or
			not playerHumanoid or not playerHumanoid.Parent then
			cleanup()
			return
		end
		local currentPlayerPosition = playerRoot.Position
		local currentTargetPosition = targetRoot.Position
		local directionToTarget = (currentTargetPosition - currentPlayerPosition)
		local distance = directionToTarget.Magnitude

		if distance <= STOP_PULLING_DISTANCE or (tick() - startTime) >= MAX_DURATION then
			cleanup()
			if targetCharacter:HasTag("stunned") then
				targetCharacter:RemoveTag("stunned")
			end
			guiModule.changePlayerStats(targetPlayer, {
				stunned = false
			})
			guiModule.changePlayerStats(playerPlayer, {
				stunned = false
			})
			return
		end

		if distance > 0.01 then
			local velocityVector = directionToTarget.Unit * PULL_SPEED
			local yVelocity = math.min(velocityVector.Y, 0)
			playerRoot.AssemblyLinearVelocity = Vector3.new(velocityVector.X, yVelocity, velocityVector.Z)
		else
			playerRoot.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
		end
	end)
end

local function weldToTarget(pusherCharacter: any, targetCharacter: any, hitbox: any): ()
	if not pusherCharacter:HasTag("pushing") then
		return
	end
	if not pusherCharacter or not targetCharacter then
		return
	end

	local pusherPlayer = Players:GetPlayerFromCharacter(pusherCharacter)
	local targetPlayer = Players:GetPlayerFromCharacter(targetCharacter)
	local displayPlayer = pusherPlayer and displayPlayers:FindFirstChild(pusherPlayer.Name)
	local targetDisplayer = targetPlayer and displayPlayers:FindFirstChild(targetPlayer.Name)

	-- [V22 CLON] El push de Metal también puede LLEVARSE al señuelo (decoy):
	-- antes este guard abortaba porque el decoy no tiene displayPlayer. El weld
	-- le añade el tag "stunned" (ya existente abajo), su IA se congela con anim
	-- de stun y cleanupPushWeld lo libera a los 2.8s, como a un jugador.
	local isDecoyTarget = targetCharacter:HasTag("decoy")
	if not displayPlayer or (not targetDisplayer and not isDecoyTarget) then
		return
	end
	local playerHumanoid = pusherCharacter:FindFirstChildOfClass("Humanoid")
	local targetHumanoid = targetCharacter:FindFirstChildOfClass("Humanoid")
	if not playerHumanoid or not targetHumanoid then
		return
	end
	local targetRoot = targetCharacter:FindFirstChild("HumanoidRootPart")
	if not targetRoot then
		return
	end

	guiModule.changePlayerStats(targetPlayer, {
		stunned = true
	})

	if not targetCharacter:HasTag("stunned") then
		targetCharacter:AddTag("stunned")
	end

	if not pusherCharacter:HasTag("iframes") then
		pusherCharacter:AddTag("invincibility")
		pusherCharacter:AddTag("iframes")
	end

	local pushMotor = Instance.new("Motor6D")
	pushMotor.Name = "pushMotor_" .. pusherCharacter.Name .. "_to_" .. targetCharacter.Name
	pushMotor.Part0 = hitbox
	pushMotor.Part1 = targetRoot

	for _, part in ipairs(targetCharacter:GetChildren()) do
		if part:IsA("BasePart") then
			part.Massless = true
		end
	end

	local offsetDistance = 2
	local C0_offset_from_hitbox = CFrame.new(-offsetDistance, 0, 0)
	local joint_world_cframe = hitbox.CFrame * C0_offset_from_hitbox
	local target_final_pos_world = joint_world_cframe.Position
	local desired_target_world_cframe_aligned_with_push = CFrame.new(target_final_pos_world) * joint_world_cframe.Rotation
	local rotation_to_face_away = CFrame.Angles(0, -math.rad(90), 0)
	local desired_target_world_cframe_facing_away = desired_target_world_cframe_aligned_with_push * rotation_to_face_away
	local C1_calculated = desired_target_world_cframe_facing_away:ToObjectSpace(joint_world_cframe)

	pushMotor.C0 = C0_offset_from_hitbox
	pushMotor.C1 = C1_calculated
	pushMotor.Parent = hitbox

	local pushingValue = Instance.new("BoolValue")
	pushingValue.Name = "pushing"
	pushingValue.Value = true
	pushingValue.Parent = displayPlayer

	local pushedValue = Instance.new("BoolValue")
	pushedValue.Name = "pushed"
	pushedValue.Value = true
	pushedValue.Parent = targetDisplayer

	activeWelds[pusherCharacter] = activeWelds[pusherCharacter] or {}
	local weldData = {
		weld = pushMotor,
		target = targetCharacter,
		pushingValue = pushingValue,
		pushedValue = pushedValue,
	}
	table.insert(activeWelds[pusherCharacter], weldData)

	task.delay(2.8, function()
		cleanupPushWeld(pusherCharacter, weldData)
	end)
end

function metalsonic.forceRemovePush(Player: Player)
	if not Player then
		return
	end
	local Character = Player.Character
	if not Character then
		return
	end
	local WeldData = activeWelds[Character] :: {weld: Motor6D, target: Model | Instance, pushingValue: BoolValue, pushedValue: BoolValue}
	if not WeldData then
		return
	end
	cleanupPushWeld(Character, WeldData);
end

function metalsonic.equipGrapple(player: Player): ()
	soundEffects.playSound(player, "grappleEquip")
end

function metalsonic.grapple(player: Player, grappleTarget: any, grapplePosition: Vector3): ()
	if not player or not player.Parent then
		return
	end
	if processingGrapple[player] then return end
	processingGrapple[player] = true
	task.delay(1, function()
		if processingGrapple[player] then processingGrapple[player] = nil end
	end)

	if cooldowns.isOnCooldown(player, "metalsonicGrappleCooldown") then
		return
	end

	local character: any = player.Character
	if not character then
		return
	end
	if not isStudio then
		if not character:HasTag("in-game") or not character:HasTag("metalsonic") then
			return
		end
	end

	local arm1 = character:FindFirstChild("arm1")
	local grappleModel: any = arm1 and arm1:FindFirstChild("grapple")
	if not grappleModel or not grappleModel:FindFirstChild("middle") then
		return
	end

	local cannonPosition = grappleModel.middle.Position
	local calculatedMagnitude = (grapplePosition - cannonPosition).Magnitude

	soundEffects.playSound(player, "grapple")
	replication.handleReplication(nil, "grappleProjectile", player.Character, { grapplePosition, calculatedMagnitude, grappleTarget })

	if grappleTarget and typeof(grappleTarget) == "Instance" and grappleTarget:IsA("Model") and grappleTarget:FindFirstChild("HumanoidRootPart") then

		-- APLICAR DAÑO AL IMPACTAR GANCHO (Sin Stun)
		local targetPlayer = Players:GetPlayerFromCharacter(grappleTarget)
		local targetEntity = targetPlayer or (grappleTarget:HasTag("decoy") and grappleTarget) or nil
		if targetEntity then
			stunning.ApplyDamage(targetEntity, 15) -- Daño Fijo al impactar
		end

		if grappleTarget:HasTag("kolossos") and grappleTarget:HasTag("exe") and grappleTarget:HasTag("blocking") then
			soundEffects.playSound(player, 'revertedGrapple');
			pullPlayerToTarget(character, grappleTarget)
		else
			pullTargetToPlayer(character, grappleTarget)
		end
	end

	table.insert(doFullCooldown, player)
end

function metalsonic.push(player: Player)
	if not player or not player.Parent then
		return
	end
	local character: any = player.Character
	if not character then
		return
	end
	if cooldowns.isOnCooldown(player, "metalsonicPushCooldown") then
		return
	end
	if not isStudio then
		if not character:HasTag("in-game") or not character:HasTag("metalsonic") then
			return
		end
	end
	if character:HasTag("pushing") then
		return
	end

	local torso = character:FindFirstChild("torso")
	local root = character:FindFirstChild("HumanoidRootPart") or torso
	local hitbox: any = torso and torso:FindFirstChild("pushHitbox")
	if not hitbox or not root then
		return
	end
	if doingPush[player] then
		return
	end
	doingPush[player] = true

	replication.handleReplication(nil, "metalSonicFire", character)
	soundEffects.playSound(player, 'boost');
	soundEffects.playSound(player, 'rocket');
	character:AddTag("pushing")

	local touchConnection
	touchConnection = hitbox.Touched:Connect(function(hit)
		local targetCharacter: Model = hit:FindFirstAncestorOfClass("Model")
		if not targetCharacter or not targetCharacter:FindFirstChild("Humanoid") then
			return
		end
		if targetCharacter == character then
			return
		end
		if not isStudio then
			-- [V22 CLON] el señuelo (decoy) cuenta como EXE válido para el push:
			-- Metal también puede embestirlo y llevárselo encima como a un jugador.
			if not targetCharacter:HasTag("exe") or (not targetCharacter:HasTag("in-game") and not targetCharacter:HasTag("decoy")) then
				return
			end
		end
		if targetCharacter:HasTag("stunned") then
			return
		end

		local targetPlayer = Players:GetPlayerFromCharacter(targetCharacter)
		if targetPlayer then
			local displayPlayer = displayPlayers:FindFirstChild(targetPlayer.Name)
			if displayPlayer then
				local stunnedValue = displayPlayer:FindFirstChild("stunned")
				if stunnedValue and stunnedValue.Value == true then
					return
				end
			end
		end

		if activeWelds[character] and #activeWelds[character] > 0 then
			return
		end
		if activeWelds[character] then
			for _, weldData in ipairs(activeWelds[character]) do
				if weldData.target == targetCharacter then
					return
				end
			end
		end

		for Index, Value in targetCharacter:GetChildren() do
			if Value:IsA('BasePart') then
				if Value.Name == 'HumanoidRootPart' or Value.Name == 'Torso' then
					Value.CanCollide = false
					Value.CanQuery = false
				end
				Value.Massless = true
			end
		end

		soundEffects.playSound(player, 'pushTargetHit');

		-- APLICAR DAÑO INMEDIATO AL IMPACTAR (Push)
		local tEntity = targetPlayer or (targetCharacter:HasTag("decoy") and targetCharacter) or nil
		if tEntity then
			stunning.ApplyDamage(tEntity, "MetalSonicPush")
		end

		weldToTarget(character, targetCharacter, hitbox)
	end)

	task.delay(3, function()
		if touchConnection then
			touchConnection:Disconnect()
		end
		character:RemoveTag("pushing")
		local weldsForPusher = activeWelds[character]
		if weldsForPusher then
			for i = #weldsForPusher, 1, -1 do
				cleanupPushWeld(character, weldsForPusher[i])
			end
		end
		doingPush[player] = nil
		replication.handleReplication(nil, "stopMetalSonicFire", character)
		soundEffects.stopSound(player, 'rocket');
		cooldowns.createCooldown(player, "metalsonicPushCooldown", cooldownNames[3])
	end)
end

function metalsonic.selfDestruct(player: Player): ()
	if not player or not player.Parent then
		return
	end
	if revives.isEligibleForRevive(player) then
		return
	end
	local character = player.Character
	if not character then
		return
	end
	if character:HasTag("selfDestructing") then
		return
	end
	local displayer = displayPlayers:FindFirstChild(player.Name)
	if not displayer then
		return
	end
	local displayerHealth = displayer:FindFirstChild("health")
	if not displayerHealth then
		return
	end
	if not isStudio then
		if not character:HasTag("in-game") then
			return
		end
		if not character:HasTag("metalsonic") then
			return
		end
	end

	soundEffects.playSound(player, 'selfDestructWarning');
	task.spawn(function()
		task.wait(3)
		if character and character.Parent and character:HasTag("selfDestructing") then
			character:RemoveTag("selfDestructing")
		end
	end)

	if not character:HasTag("selfDestructing") then
		character:AddTag("selfDestructing")
	end

	coroutine.wrap(function()
		task.delay(3, function()
			if character:HasTag("exe") then
				return
			end
			if not character:HasTag("alive") then
				return
			end
			soundEffects.playSound(player, 'countdown');
			soundEffects.playSound(player, 'explosion');
			local characterPivot = character:GetPivot()
			local characterPosition = characterPivot.Position

			for _, otherPlayer in pairs(Players:GetPlayers()) do
				local otherCharacter = otherPlayer.Character
				if otherCharacter and otherCharacter:HasTag("exe") then
					local otherPivot = otherCharacter:GetPivot()
					local otherPosition = otherPivot.Position
					local distance = (characterPosition - otherPosition).Magnitude
					if distance <= 50 then
						local targetHrp = otherCharacter:FindFirstChild("HumanoidRootPart")
						if targetHrp then
							local directionToTarget = (targetHrp.Position - characterPosition).Unit
							local targetHumanoid = otherCharacter:FindFirstChildOfClass("Humanoid")
							if targetHumanoid then
								local knockbackVector = directionToTarget * METAL_EXPLODE_KNOCKBACK_STRENGTH
								local knockbackInfo = {
									vector = knockbackVector,
									duration = METAL_EXPLODE_STUN_DURATION,
									power = Vector3.new(25000, 0, 25000)
								}
								stunning.ApplyStun(otherPlayer, METAL_EXPLODE_STUN_DURATION, character, knockbackInfo, "MetalSonicSelfDestruct")
								soundEffects.playSound(player, 'stun');
							end
						end
					end
				end
			end

			-- [V22 CLON] El sacrificio de Metal también alcanza al señuelo del EXE
			-- (mismo daño 120 espejado a la barra real + lanzón), como ocurriría
			-- si el EXE real estuviera dentro del radio de la explosión.
			for _, decoyModel in ipairs(CollectionService:GetTagged("decoy")) do
				if decoyModel:IsA("Model") and decoyModel.Parent then
					local decoyPivot = decoyModel:GetPivot()
					if (decoyPivot.Position - characterPosition).Magnitude <= 50 then
						local decoyRootPart = decoyModel:FindFirstChild("HumanoidRootPart")
						if decoyRootPart then
							local decoyDir = decoyRootPart.Position - characterPosition
							if decoyDir.Magnitude > 0.1 then decoyDir = decoyDir.Unit end
							stunning.ApplyDamage(decoyModel, "MetalSonicSelfDestruct", {
								vector = decoyDir * METAL_EXPLODE_KNOCKBACK_STRENGTH,
								duration = METAL_EXPLODE_STUN_DURATION,
								power = Vector3.new(25000, 0, 25000)
							})
						end
					end
				end
			end
			replication.handleReplication(nil, "replicateSelfDestructEffects", character)
			displayerHealth.Value = 0
		end)
	end)()
end

function metalsonic.cancelGrapple(player: Player): ()
	processingGrapple[player] = nil
	local index = table.find(doFullCooldown, player)
	if index then
		cooldowns.createCooldown(player, "metalsonicGrappleCooldown", cooldownNames[1])
		table.remove(doFullCooldown, index)
	else
		cooldowns.createCooldown(player, "metalsonicGrappleCooldown", cooldownNames[2])
	end
end

return metalsonic